//
//  RegisterView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showPassword: Bool = false
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    
    var body: some View {
        ZStack{
            VStack {
                
                Spacer().frame(height: 20)
                //Name Field
                TextField("", text: $name, prompt: Text("Name*").foregroundColor(Color.gray.opacity(0.9)))
                    .padding(.vertical, 10)
                    .padding(.horizontal, 20)
                    .background(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
                    .cornerRadius(25)
                    .padding(.horizontal, 20)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                
                // Email Field
                TextField("", text: $email, prompt: Text("E-mail*").foregroundColor(Color.gray.opacity(0.9)))
                    .padding(.vertical, 10)
                    .padding(.horizontal, 20)
                    .background(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                    )
                    .cornerRadius(25)
                    .padding(.horizontal, 20)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding(.top, 15)
                
                // Password Field with eye toggle
                ZStack(alignment: .trailing) {
                    if showPassword {
                        TextField("", text: $password, prompt: Text("Password*").foregroundColor(Color.gray.opacity(0.9)))
                            .padding(.vertical, 10)
                            .padding(.horizontal, 20)
                            .background(Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                            )
                            .cornerRadius(25)
                            .padding(.horizontal, 20)
                    } else {
                        SecureField("", text: $password, prompt: Text("Password*").foregroundColor(Color.gray.opacity(0.9)))
                            .padding(.vertical, 10)
                            .padding(.horizontal, 20)
                            .background(Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                            )
                            .cornerRadius(25)
                            .padding(.horizontal, 20)
                    }
                    
                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(.gray)
                            .padding(.trailing, 40)
                    }
                }
                .padding(.top, 15)
                
                if let err = authVM.errorMessage {
                    Text(err)
                        .foregroundColor(.red)
                        .padding(.top, 10)
                }
                
                Spacer()
                
                // Circular Sign In Button with arrow
                Button(action: {
                    

                        authVM.register(name: name, email: email, password: password)
                }) {
                    Image(systemName: "arrow.right")
                        .foregroundColor(.white)
                        .font(.headline)
                        .frame(width: 50, height: 50)
                        .background(Color(red: 0/255, green: 174/255, blue: 204/255))
                        .clipShape(Circle())
                    
                }
                .padding(.bottom, 50)
            }
            .navigationBarBackButtonHidden(false)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack {
                        Text("Sign Up")
                            .font(.headline)
                            .bold()
                        Spacer()
                    }
                }
            }
            .onAppear {
                authVM.errorMessage = nil
            }
            if authVM.isLoading {
                    Loader()
            }
        }
        
        
    }
}

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView()
            .environmentObject(AuthViewModel()) // inject mock AuthViewModel
    }
}
