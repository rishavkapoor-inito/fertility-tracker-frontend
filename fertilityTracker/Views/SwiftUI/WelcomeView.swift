//
//  WelcomeView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var authVM: AuthViewModel
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                Text("fertility tracker")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Color(red: 27/255, green: 48/255, blue: 55/255))
                Text("Use Fertility Tracker to identify your most fertile days and confirm ovulation.")
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                    .padding(.horizontal, 40)
                    .foregroundColor(.black.opacity(0.7))
                
                Spacer()
                
                VStack(spacing: 16) {
                    // Sign In Button
                    NavigationLink(destination: LoginView()) {
                        Text("Sign In")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(25)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                            )
                    }
                    
                    // Sign Up Button
                    NavigationLink(destination: RegisterView()) {
                        Text("Sign Up")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(red: 0/255, green: 174/255, blue: 204/255))
                            .foregroundColor(.white)
                            .cornerRadius(25)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
            }
            .background(Color(red: 235/255, green: 247/255, blue: 250/255).ignoresSafeArea())
        }
        }
            
}

#Preview {
    WelcomeView()
}
