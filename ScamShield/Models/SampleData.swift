//
//  SampleData.swift
//  ScamShield
//
//  Sample checks used by #Preview so previews never call the AI.
//

import Foundation
import SwiftData

extension ScamCheck {

    static func sample(_ level: RiskLevel = .high) -> ScamCheck {
        switch level {
        case .high:
            ScamCheck(
                inputText: "URGENT: Your bank account has been suspended. Verify your password within 24 hours at http://bit.ly/secure-login or it will be closed.",
                riskLevel: .high,
                redFlags: ["Creates urgency or pressure", "Asks for personal or login information", "Contains a shortened or suspicious link"],
                explanation: "The message pressures you to act fast and asks for your password through a shortened link, which is typical of phishing.",
                advice: ["Do not click the link.", "Call your bank using the number on your card.", "Delete the message."],
                fromScreenshot: false,
                usedAppleIntelligence: true)
        case .medium:
            ScamCheck(
                inputText: "Your parcel could not be delivered. Reschedule here.",
                riskLevel: .medium,
                redFlags: ["Unexpected delivery notice"],
                explanation: "Delivery scams are common, but this message has little detail, so it is hard to be sure.",
                advice: ["Check the carrier's official website.", "Do not enter payment details."],
                fromScreenshot: true,
                usedAppleIntelligence: false,
                createdAt: .now.addingTimeInterval(-86_400))
        case .low:
            ScamCheck(
                inputText: "Hi! Are we still meeting for lunch at noon tomorrow?",
                riskLevel: .low,
                redFlags: [],
                explanation: "This looks like a normal personal message with no pressure, links, or requests for money.",
                advice: ["No action needed."],
                fromScreenshot: false,
                usedAppleIntelligence: true,
                createdAt: .now.addingTimeInterval(-172_800))
        }
    }

    static func samples() -> [ScamCheck] {
        [sample(.high), sample(.medium), sample(.low)]
    }
}

@MainActor
enum PreviewData {

    /// In-memory container filled with sample checks.
    static func container() -> ModelContainer {
        let container = try! ModelContainer(
            for: ScamCheck.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        for check in ScamCheck.samples() {
            container.mainContext.insert(check)
        }
        return container
    }
}
