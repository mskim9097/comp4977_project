//
//  CheckMessageIntent.swift
//  ScamShield
//
//  App Intent: "Check a message with ScamShield" from Siri or the Shortcuts app.
//  Uses the same analyzer as the app and saves the result to History.
//  Not covered in the course (bonus).
//

import AppIntents
import SwiftData

struct CheckMessageIntent: AppIntent {

    static let title: LocalizedStringResource = "Check a message"
    static let description = IntentDescription("Checks a suspicious message for scam signs.")

    @Parameter(title: "Message", requestValueDialog: "What message do you want to check?")
    var message: String

    static var parameterSummary: some ParameterSummary {
        Summary("Check \(\.$message)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let result = await ScamAnalyzer().analyze(message)
        let analysis = result.analysis

        let container = try ModelContainer(for: ScamCheck.self)
        container.mainContext.insert(ScamCheck(
            inputText: String(message.trimmingCharacters(in: .whitespacesAndNewlines).prefix(ScamAnalyzer.maxInputLength)),
            riskLevel: analysis.riskLevel,
            redFlags: analysis.redFlags,
            explanation: analysis.explanation,
            advice: analysis.advice,
            fromScreenshot: false,
            usedAppleIntelligence: result.usedAppleIntelligence))
        try container.mainContext.save()

        let level: String
        switch analysis.riskLevel {
        case .low: level = String(localized: "Low risk")
        case .medium: level = String(localized: "Medium risk")
        case .high: level = String(localized: "High risk")
        }
        let advice = analysis.advice.first.map { " \($0)" } ?? ""
        return .result(dialog: IntentDialog(stringLiteral: "\(level). \(analysis.explanation)\(advice)"))
    }
}
