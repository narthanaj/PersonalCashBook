//
//  PersonalCashBookApp.swift
//  PersonalCashBook
//
//  Created by Narthana Jananjaya on 2025-09-30.
//

import SwiftUI
import FirebaseCore

@main
struct PersonalCashBookApp: App {
    @StateObject private var authService = AuthenticationService()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authService)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var authService: AuthenticationService

    var body: some View {
        Group {
            if authService.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
    }
}
