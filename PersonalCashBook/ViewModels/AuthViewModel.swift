//
//  AuthViewModel.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import Foundation
import Combine
import SwiftUI
import AuthenticationServices
import FirebaseAuth

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var displayName = ""
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showError = false
    @Published var isSignUpMode = false

    private let authService = AuthenticationService()

    var isAuthenticated: Bool {
        authService.isAuthenticated
    }

    var currentUser: FirebaseAuth.User? {
        authService.user
    }

    var isFormValid: Bool {
        if isSignUpMode {
            return !email.isEmpty &&
                   !password.isEmpty &&
                   !confirmPassword.isEmpty &&
                   !displayName.isEmpty &&
                   password == confirmPassword &&
                   password.count >= 6
        } else {
            return !email.isEmpty && !password.isEmpty
        }
    }

    var passwordsMatch: Bool {
        password == confirmPassword
    }

    // MARK: - Authentication Methods

    func signIn() async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = ""
        showError = false

        do {
            try await authService.signIn(email: email, password: password)
            clearForm()
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "An unexpected error occurred"
            showError = true
        }

        isLoading = false
    }

    func signUp() async {
        guard !isLoading else { return }
        guard passwordsMatch else {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }

        isLoading = true
        errorMessage = ""
        showError = false

        do {
            try await authService.signUp(
                email: email,
                password: password,
                displayName: displayName.isEmpty ? nil : displayName
            )
            clearForm()
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "An unexpected error occurred"
            showError = true
        }

        isLoading = false
    }

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = ""
        showError = false

        do {
            try await authService.signInWithApple(credential: credential)
            clearForm()
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "An unexpected error occurred"
            showError = true
        }

        isLoading = false
    }

    func signOut() {
        do {
            try authService.signOut()
            clearForm()
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "Failed to sign out"
            showError = true
        }
    }

    func resetPassword() async {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address"
            showError = true
            return
        }

        isLoading = true
        errorMessage = ""
        showError = false

        do {
            try await authService.resetPassword(email: email)
            errorMessage = "Password reset email sent. Check your inbox."
            showError = true
        } catch let error as AuthError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "Failed to send password reset email"
            showError = true
        }

        isLoading = false
    }

    func toggleAuthMode() {
        isSignUpMode.toggle()
        clearForm()
    }

    func dismissError() {
        showError = false
        errorMessage = ""
    }

    private func clearForm() {
        email = ""
        password = ""
        confirmPassword = ""
        displayName = ""
        errorMessage = ""
        showError = false
    }

    // MARK: - Apple Sign In Support

    func startSignInWithAppleFlow() -> String {
        return authService.startSignInWithAppleFlow()
    }
}

// MARK: - Input Validation

extension AuthViewModel {
    var emailValidationMessage: String? {
        if email.isEmpty {
            return nil
        }

        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)

        return emailPredicate.evaluate(with: email) ? nil : "Invalid email format"
    }

    var passwordValidationMessage: String? {
        if password.isEmpty {
            return nil
        }

        return password.count >= 6 ? nil : "Password must be at least 6 characters"
    }

    var confirmPasswordValidationMessage: String? {
        if confirmPassword.isEmpty || !isSignUpMode {
            return nil
        }

        return passwordsMatch ? nil : "Passwords do not match"
    }
}
