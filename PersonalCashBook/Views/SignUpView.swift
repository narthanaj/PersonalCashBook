//
//  SignUpView.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import SwiftUI

struct SignUpView: View {
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        LoginView()
            .onAppear {
                viewModel.isSignUpMode = true
            }
    }
}

#Preview {
    SignUpView()
}
