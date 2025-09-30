//
//  LoginView.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    formSection
                    actionButtons
                    appleSignInButton
                    footerSection
                }
                .padding(.horizontal, 24)
                .padding(.top, 40)
            }
            .background(Color(.systemBackground))
            .navigationBarHidden(true)
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") {
                viewModel.dismissError()
            }
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)

            Text("Personal CashBook")
                .font(.title)
                .fontWeight(.bold)

            Text(viewModel.isSignUpMode ? "Create your account" : "Welcome back")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var formSection: some View {
        VStack(spacing: 16) {
            if viewModel.isSignUpMode {
                CustomTextField(
                    title: "Display Name",
                    text: $viewModel.displayName,
                    placeholder: "Enter your name",
                    icon: "person.fill"
                )
            }

            CustomTextField(
                title: "Email",
                text: $viewModel.email,
                placeholder: "Enter your email",
                icon: "envelope.fill",
                keyboardType: .emailAddress,
                autocapitalization: .never,
                validationMessage: viewModel.emailValidationMessage
            )

            CustomTextField(
                title: "Password",
                text: $viewModel.password,
                placeholder: "Enter your password",
                icon: "lock.fill",
                isSecure: true,
                validationMessage: viewModel.passwordValidationMessage
            )

            if viewModel.isSignUpMode {
                CustomTextField(
                    title: "Confirm Password",
                    text: $viewModel.confirmPassword,
                    placeholder: "Confirm your password",
                    icon: "lock.fill",
                    isSecure: true,
                    validationMessage: viewModel.confirmPasswordValidationMessage
                )
            }

            if !viewModel.isSignUpMode {
                HStack {
                    Spacer()
                    Button("Forgot Password?") {
                        Task {
                            await viewModel.resetPassword()
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: {
                Task {
                    if viewModel.isSignUpMode {
                        await viewModel.signUp()
                    } else {
                        await viewModel.signIn()
                    }
                }
            }) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }

                    Text(viewModel.isSignUpMode ? "Sign Up" : "Sign In")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(viewModel.isFormValid ? Color.blue : Color.gray)
                .cornerRadius(12)
            }
            .disabled(!viewModel.isFormValid || viewModel.isLoading)

            Button(action: viewModel.toggleAuthMode) {
                Text(viewModel.isSignUpMode ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }
        }
    }

    private var appleSignInButton: some View {
        VStack(spacing: 16) {
            HStack {
                Rectangle()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(height: 1)

                Text("or")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Rectangle()
                    .fill(Color.secondary.opacity(0.3))
                    .frame(height: 1)
            }

            SignInWithAppleButton(
                onRequest: { request in
                    request.requestedScopes = [.fullName, .email]
                    request.nonce = viewModel.startSignInWithAppleFlow()
                },
                onCompletion: { result in
                    switch result {
                    case .success(let authorization):
                        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
                            Task {
                                await viewModel.signInWithApple(credential: appleIDCredential)
                            }
                        }
                    case .failure(let error):
                        print("Apple Sign In failed: \(error)")
                    }
                }
            )
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: 50)
            .cornerRadius(12)
        }
    }

    private var footerSection: some View {
        VStack(spacing: 8) {
            Text("By continuing, you agree to our")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack(spacing: 16) {
                Button("Terms of Service") {
                    // Handle terms of service
                }

                Button("Privacy Policy") {
                    // Handle privacy policy
                }
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .padding(.top, 20)
    }
}

struct CustomTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var isSecure: Bool = false
    var validationMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(.secondary)
                    .frame(width: 20)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if isSecure {
                        SecureField(placeholder, text: $text)
                            .textInputAutocapitalization(autocapitalization)
                    } else {
                        TextField(placeholder, text: $text)
                            .keyboardType(keyboardType)
                            .textInputAutocapitalization(autocapitalization)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .cornerRadius(12)

            if let validationMessage = validationMessage {
                Text(validationMessage)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal, 4)
            }
        }
    }
}

#Preview {
    LoginView()
}
