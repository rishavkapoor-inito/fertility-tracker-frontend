//
//  ProfileView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    
    var body: some View {
        ZStack{VStack(spacing: 24) {
            // Avatar
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundColor(Color(red: 0/255, green: 174/255, blue: 204/255))
                .padding(.top, 40)
            
            // Name & Email
            VStack(spacing: 8) {
                Text( authVM.user?.name ?? "No Name")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text( authVM.user?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Divider().padding(.horizontal)
            
            // Logout Button
            Button(action: {
                authVM.logout()
            }) {
                Text("Logout")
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
            .padding(.horizontal)
            
            if let err = authVM.errorMessage {
                Text(err)
                    .foregroundColor(.red)
                    .padding(.top, 10)
            }
            
            Spacer()
        }}
        .padding()
        .onAppear {
            authVM.fetchProfile()
            authVM.errorMessage = nil
        }
        .navigationTitle("Profile")
        
        if authVM.isLoading {
            Loader()
        }
        
    }
    
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(AuthViewModel()) // inject mock AuthViewModel
    }
}
