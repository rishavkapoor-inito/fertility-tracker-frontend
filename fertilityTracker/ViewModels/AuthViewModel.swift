//
//  AuthViewModel.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import Foundation
import Combine

final class AuthViewModel: ObservableObject {
    
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var user: User?
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        self.isAuthenticated = AuthService.shared.accessToken != nil
        NotificationCenter.default
               .publisher(for: .userDidLogout)
               .sink { [weak self] _ in
                   self?.isAuthenticated = false
               }
               .store(in: &cancellables)
    }
    
    func login(email: String, password: String) {
        
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."
            return
        }
        guard email.isValidEmail else {
            errorMessage = "Please enter a valid email address."
            return
        }
        
        isLoading = true
        AuthService.shared.login(email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let err) = completion {
                    self?.errorMessage = err.localizedDescription
                }
            } receiveValue: { [weak self] auth in
                AuthService.shared.saveTokens(access: auth.accessToken, refresh: auth.refreshToken, expiry: auth.access_expires_at)
                self?.isAuthenticated = true
            }
            .store(in: &cancellables)
    }
    
    func logout() {
        isLoading = true
        guard let refreshToken = AuthService.shared.refreshToken else {
            AuthService.shared.clearTokens()
            isAuthenticated = false
            return
        }
        
        AuthService.shared.logout(refreshToken: refreshToken)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                // Always clear tokens, regardless of success/failure
                AuthService.shared.clearTokens()
                self?.isLoading = false
                self?.isAuthenticated = false
                if case .failure(let err) = completion {
                    self?.errorMessage = err.localizedDescription
                }
            } receiveValue: { _ in
                // Nothing else to handle
            }
            .store(in: &cancellables)
    }
    
    
    
    func register(name: String, email: String, password: String) {
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "All fields are required."
            return
        }
        guard email.isValidEmail else {
            errorMessage = "Please enter a valid email address."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Minimum password length should be 6."
            return
        }
        
        isLoading = true
        AuthService.shared.register(name: name, email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let err) = completion {
                    self?.errorMessage = err.localizedDescription
                }
            } receiveValue: { [weak self] auth in
                AuthService.shared.saveTokens(access: auth.accessToken, refresh: auth.refreshToken, expiry: auth.access_expires_at)
                self?.isAuthenticated = true
            }
            .store(in: &cancellables)
    }
    
    func fetchProfile() {
        isLoading = true
        AuthService.shared.fetchProfile()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let err) = completion {
                    self?.errorMessage = err.localizedDescription
                }
            } receiveValue: { [weak self] user in
                self?.user = user
            }
            .store(in: &cancellables)
    }
    
}



