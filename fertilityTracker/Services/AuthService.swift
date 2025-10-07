import Foundation
import Combine

final class AuthService {
    static let shared = AuthService()
    private init() {}
    
    private let keychain = KeychainHelper.shared
    private let accessTokenKey = "accessToken"
    private let refreshTokenKey = "refreshToken"
    private let accessExpiryKey = "accessExpiry"
    
    var accessToken: String? {
        guard let data = keychain.read(service: "com.fertility", account: accessTokenKey),
              let token = String(data: data, encoding: .utf8) else { return nil }
        return token
    }
    
    var accessExpiresAt: Date? {
        guard let data = keychain.read(service: "com.fertility", account: accessExpiryKey) else {
            return nil
        }
        
        // Try to decode as a timestamp (Double)
        if let timeInterval = String(data: data, encoding: .utf8),
           let timestamp = Double(timeInterval) {
            return Date(timeIntervalSince1970: timestamp)
        }
        
        // Fallback: try JSON decoding (for backward compatibility)
        if let date = try? JSONDecoder().decode(Date.self, from: data) {
            return date
        }
        
        return nil
    }
   
    func saveTokens(access: String, refresh: String, expiry: Date) {
        keychain.save(Data(access.utf8), service: "com.fertility", account: accessTokenKey)
        keychain.save(Data(refresh.utf8), service: "com.fertility", account: refreshTokenKey)
        
        // Save as timestamp string for simpler retrieval
        let timestamp = String(expiry.timeIntervalSince1970)
        keychain.save(Data(timestamp.utf8), service: "com.fertility", account: accessExpiryKey)
    }
    
    var refreshToken: String? {
        guard let data = keychain.read(service: "com.fertility", account: refreshTokenKey),
              let token = String(data: data, encoding: .utf8) else { return nil }
        return token
    }
    
    func clearTokens() {
        keychain.delete(service: "com.fertility", account: accessTokenKey)
        keychain.delete(service: "com.fertility", account: refreshTokenKey)
        keychain.delete(service: "com.fertility", account: accessExpiryKey)
    }
    
    //API Calls
    
    func login(email: String, password: String) -> AnyPublisher<AuthResponse, APIError> {
        let body = ["email": email, "password": password]
        return APIClient.shared.request("/api/auth/login",
                                        method: "POST",
                                        body: try? JSONSerialization.data(withJSONObject: body),
                                        requiresAuth: false,
                                        skipRetryOn401: true)
    }
    
    func register(name: String, email: String, password: String) -> AnyPublisher<AuthResponse, APIError> {
        let body = ["name": name, "email": email, "password": password]
        return APIClient.shared.request("/api/auth/register",
                                        method: "POST",
                                        body: try? JSONSerialization.data(withJSONObject: body),
                                        requiresAuth: false,
                                        skipRetryOn401: true)
    }
    
    func fetchProfile() -> AnyPublisher<User, APIError> {
        return APIClient.shared.request("/api/auth")
    }
    
    func logout(refreshToken: String) -> AnyPublisher<Bool, APIError> {
        let body = ["refreshToken": refreshToken]
        let publisher: AnyPublisher<EmptyResponse, APIError> = APIClient.shared.request(
            "/api/auth/logout",
            method: "POST",
            body: try? JSONSerialization.data(withJSONObject: body)
        )
        
        return publisher
            .map { _ in true }
            .eraseToAnyPublisher()
    }
    
    func refreshAccessTokenIfNeeded() -> AnyPublisher<String, APIError> {
        if let expiry = accessExpiresAt,
           expiry > Date(),
           let token = accessToken {
            print("Access token still valid")
            return Just(token)
                .setFailureType(to: APIError.self)
                .eraseToAnyPublisher()
        }
        
        print("Access token expired or missing, refreshing...")
        return forceRefreshAccessToken()
    }
    
    func forceRefreshAccessToken() -> AnyPublisher<String, APIError> {
        guard let refreshToken = refreshToken else {
            print("Refresh token missing — logging out user")
            self.clearTokens()
            NotificationCenter.default.post(name: .userDidLogout, object: nil)
            return Fail(error: .server("Refresh token missing"))
                .eraseToAnyPublisher()
        }
        
        let body = ["refreshToken": refreshToken]
        return APIClient.shared.request("/api/auth/refresh",
                                        method: "POST",
                                        body: try? JSONSerialization.data(withJSONObject: body),
                                        requiresAuth: false,
                                        skipRetryOn401: true)
            .map { (resp: AuthResponse) -> String in
                print("Token refresh successful")
                self.saveTokens(access: resp.accessToken,
                                refresh: resp.refreshToken,
                                expiry: resp.access_expires_at)
                return resp.accessToken
            }
            .catch { error -> AnyPublisher<String, APIError> in
                // Handle any error during refresh as a logout scenario
                // This includes 401 (refresh token expired), 403, or server errors
                print("Token refresh failed: \(error.localizedDescription) — logging out user")
                self.clearTokens()
                NotificationCenter.default.post(name: .userDidLogout, object: nil)
                
                return Fail(error: error).eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}
