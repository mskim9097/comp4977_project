//
//  ScamCheck.swift
//  ScamShield
//
//  One saved check. SwiftData @Model, same style as Movie in week05.
//

import Foundation
import SwiftData

@Model
class ScamCheck {
    var inputText: String
    var riskLevel: String          // RiskLevel raw value, kept as String for easy @Query filtering
    var redFlags: [String]
    var explanation: String
    var advice: [String]
    var fromScreenshot: Bool
    var usedAppleIntelligence: Bool
    var createdAt: Date

    init(inputText: String,
         riskLevel: RiskLevel,
         redFlags: [String],
         explanation: String,
         advice: [String],
         fromScreenshot: Bool,
         usedAppleIntelligence: Bool,
         createdAt: Date = .now) {
        self.inputText = inputText
        self.riskLevel = riskLevel.rawValue
        self.redFlags = redFlags
        self.explanation = explanation
        self.advice = advice
        self.fromScreenshot = fromScreenshot
        self.usedAppleIntelligence = usedAppleIntelligence
        self.createdAt = createdAt
    }

    var risk: RiskLevel {
        RiskLevel(rawValue: riskLevel) ?? .medium
    }
}
