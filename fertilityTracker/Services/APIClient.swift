import Foundation
import Combine
import UIKit

final class APIClient {
    static let shared = APIClient()
    private init() {}
    
    private var baseURL = URL(string: K.backendBaseURL)!
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Authorized Request
    private func authorizedRequest(_ request: URLRequest, token: String) -> URLRequest {
        var r = request
        r.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return r
    }
    
    // MARK: - Generic API Request with optional auth
    func request<T: Decodable>(
        _ endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        requiresAuth: Bool = true,
        isRetry: Bool = false,
        skipRetryOn401: Bool = false
    ) -> AnyPublisher<T, APIError> {
        
        func makeRequest(token: String? = nil) -> AnyPublisher<T, APIError> {
            guard let url = URL(string: endpoint, relativeTo: self.baseURL) else {
                return Fail(error: .url).eraseToAnyPublisher()
            }
            var req = URLRequest(url: url)
            req.httpMethod = method
            if let body = body {
                req.httpBody = body
                req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            }
            if let token = token {
                req = self.authorizedRequest(req, token: token)
            }
            
            return URLSession.shared.dataTaskPublisher(for: req)
                .tryMap { data, response in
                    guard let http = response as? HTTPURLResponse else { throw APIError.unknown }
                    
                    // Check for 401/403 - token expired
                    // For non-auth requests (login/register), treat 401 as invalid credentials
                    if http.statusCode == 401 || http.statusCode == 403 {
                        // If this is a non-auth request, decode and return the server error message
                        if !requiresAuth {
                            if let decoded = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                                throw APIError.server(decoded.error)
                            } else {
                                throw APIError.server("Invalid credentials")
                            }
                        }
                        throw APIError.unauthorized
                    }
                    
                    if 200..<300 ~= http.statusCode {
                        let decoder = JSONDecoder()
                        decoder.dateDecodingStrategy = .custom { decoder -> Date in
                            let container = try decoder.singleValueContainer()
                            let dateStr = try container.decode(String.self)
                            let formatter = ISO8601DateFormatter()
                            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                            if let date = formatter.date(from: dateStr) { return date }
                            formatter.formatOptions = [.withInternetDateTime]
                            if let date = formatter.date(from: dateStr) { return date }
                            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(dateStr)")
                        }
                        return try decoder.decode(T.self, from: data)
                    } else {
                        if let decoded = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                            throw APIError.server(decoded.error)
                        } else {
                            let msg = String(data: data, encoding: .utf8) ?? "Unknown server error"
                            throw APIError.server(msg)
                        }
                    }
                }
                .mapError { error in
                    if let apiError = error as? APIError { return apiError }
                    else if let urlError = error as? URLError {
                        switch urlError.code {
                        case .notConnectedToInternet: return .server("No internet connection")
                        case .cannotFindHost: return .server("Cannot find server")
                        case .timedOut: return .server("Request timed out")
                        default: return .server(urlError.localizedDescription)
                        }
                    } else { return .unknown }
                }
                .eraseToAnyPublisher()
        }
        
        if requiresAuth {
            return AuthService.shared.refreshAccessTokenIfNeeded()
                .flatMap { token in makeRequest(token: token) }
                .catch { error -> AnyPublisher<T, APIError> in
                    // If we get unauthorized and haven't retried yet, try refreshing token
                    // BUT skip retry for login/register endpoints (skipRetryOn401)
                    if case .unauthorized = error, !isRetry, !skipRetryOn401 {
                        print("Access token expired, attempting refresh...")
                        return AuthService.shared.forceRefreshAccessToken()
                            .flatMap { newToken -> AnyPublisher<T, APIError> in
                                // Retry the original request with new token
                                return self.request(endpoint, method: method, body: body, requiresAuth: true, isRetry: true, skipRetryOn401: skipRetryOn401)
                            }
                            .eraseToAnyPublisher()
                    }
                    return Fail(error: error).eraseToAnyPublisher()
                }
                .eraseToAnyPublisher()
        } else {
            return makeRequest()
        }
    }
    
    // MARK: - Image Upload with optional auth
    func uploadImage(
        endpoint: String,
        image: UIImage,
        fieldName: String = "image",
        requiresAuth: Bool = true,
        isRetry: Bool = false
    ) -> AnyPublisher<StartTestResponse, APIError> {
        
        func makeUpload(token: String? = nil) -> AnyPublisher<StartTestResponse, APIError> {
            guard let url = URL(string: endpoint, relativeTo: self.baseURL) else {
                return Fail(error: .url).eraseToAnyPublisher()
            }
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            
            let boundary = "Boundary-\(UUID().uuidString)"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            if let token = token {
                request = self.authorizedRequest(request, token: token)
            }
            
            var data = Data()
            let filename = "photo.jpg"
            let mimetype = "image/jpeg"
            
            guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                return Fail(error: .unknown).eraseToAnyPublisher()
            }
            
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
            data.append("Content-Type: \(mimetype)\r\n\r\n".data(using: .utf8)!)
            data.append(imageData)
            data.append("\r\n".data(using: .utf8)!)
            data.append("--\(boundary)--\r\n".data(using: .utf8)!)
            
            return URLSession.shared.uploadTaskPublisher(for: request, from: data)
                .mapError { _ in APIError.unknown }
                .flatMap { data, response -> AnyPublisher<StartTestResponse, APIError> in
                    guard let http = response as? HTTPURLResponse else {
                        return Fail(error: .unknown).eraseToAnyPublisher()
                    }
                    
                    // Check for 401/403 - token expired
                    if http.statusCode == 401 || http.statusCode == 403 {
                        return Fail(error: .unauthorized).eraseToAnyPublisher()
                    }
                    
                    guard 200..<300 ~= http.statusCode else {
                        let msg = String(data: data, encoding: .utf8) ?? "Server error"
                        return Fail(error: .server(msg)).eraseToAnyPublisher()
                    }
                    
                    do {
                        let decoded = try JSONDecoder().decode(StartTestResponse.self, from: data)
                        return Just(decoded).setFailureType(to: APIError.self).eraseToAnyPublisher()
                    } catch {
                        return Fail(error: .decoding).eraseToAnyPublisher()
                    }
                }
                .eraseToAnyPublisher()
        }
        
        if requiresAuth {
            return AuthService.shared.refreshAccessTokenIfNeeded()
                .flatMap { token in makeUpload(token: token) }
                .catch { error -> AnyPublisher<StartTestResponse, APIError> in
                    // If we get unauthorized and haven't retried yet, try refreshing token
                    if case .unauthorized = error, !isRetry {
                        print("Access token expired during upload, attempting refresh...")
                        return AuthService.shared.forceRefreshAccessToken()
                            .flatMap { newToken -> AnyPublisher<StartTestResponse, APIError> in
                                // Retry the upload with new token
                                return self.uploadImage(endpoint: endpoint, image: image, fieldName: fieldName, requiresAuth: true, isRetry: true)
                            }
                            .eraseToAnyPublisher()
                    }
                    return Fail(error: error).eraseToAnyPublisher()
                }
                .eraseToAnyPublisher()
        } else {
            return makeUpload()
        }
    }
}
