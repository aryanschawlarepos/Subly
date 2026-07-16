//
//  SublyApp.swift
//  Subly
//

import SwiftUI
import SwiftData

@main
struct SublyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: Subscription.self)
    }
}
