//
//  ScamShieldApp.swift
//  ScamShield
//

import SwiftUI
import SwiftData

@main
struct ScamShieldApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: ScamCheck.self)
    }
}
