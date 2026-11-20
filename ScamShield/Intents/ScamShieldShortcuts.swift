//
//  ScamShieldShortcuts.swift
//  ScamShield
//

import AppIntents

struct ScamShieldShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CheckMessageIntent(),
            phrases: [
                "Check a message with \(.applicationName)",
                "Scan a message with \(.applicationName)"
            ],
            shortTitle: "Check a message",
            systemImageName: "checkmark.shield")
    }
}
