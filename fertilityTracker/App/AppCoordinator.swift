//
//  AppCoordinator.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

struct AppCoordinator: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showingSplash = true
    @State private var splashOpacity = 1.0
    
    var body: some View {
        Group {
            if showingSplash {
                SplashView()
                    .opacity(splashOpacity)
                    .onAppear {
                        // Start fade out after 1 second
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            withAnimation(.easeOut(duration: 0.5)) {
                                splashOpacity = 0
                            }
                            // Remove splash screen after animation
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                showingSplash = false
                            }
                        }
                    }
            } else {
                if authVM.isAuthenticated {
                    MainTabView()
                        .environmentObject(authVM)
                } else {
                    WelcomeView()
                        .environmentObject(authVM)
                }
            }
        }
    }
}

#Preview {
    AppCoordinator()
}
