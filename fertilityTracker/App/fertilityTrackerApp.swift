//
//  fertilityTrackerApp.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

let useSwiftUI = true

@main
struct fertilityTrackerApp: App {
    @StateObject private var authVM = AuthViewModel()
    var body: some Scene {
        WindowGroup {
            if useSwiftUI {
                AppCoordinator()
                    .environmentObject(authVM)
            } else {
                
            }
        }
    }
}
