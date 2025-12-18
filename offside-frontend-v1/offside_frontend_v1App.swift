//
//  offside_frontend_v1App.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import SwiftUI

@main
struct offside_frontend_v1App: App {
    let persistenceController = PersistenceController.shared
    @State private var showMainContent = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showMainContent {
                    HomeScreen()
                        .transition(.opacity)
                } else {
                    Splashscreen(onComplete: {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showMainContent = true
                        }
                    })
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: showMainContent)
        }
    }
}
