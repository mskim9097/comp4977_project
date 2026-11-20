//
//  CheckViewModel.swift
//  ScamShield
//
//  Same MVVM style as ContentViewModel in week05 (MovieFactsMVVM).
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class CheckViewModel {
    var text = ""
    var fromScreenshot = false
    var isLoading = false
    var statusMessage = ""
    var errorMessage: String?

    private let analyzer = ScamAnalyzer()
    private let ocr = OCRService()

    var canAnalyze: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    var isTooLong: Bool {
        text.count > ScamAnalyzer.maxInputLength
    }

    /// Reads the text out of a screenshot and puts it in the message box.
    func loadScreenshot(_ data: Data?) async {
        guard let data else {
            errorMessage = String(localized: "The image could not be loaded.")
            return
        }
        isLoading = true
        statusMessage = String(localized: "Reading text from the screenshot...")
        errorMessage = nil
        do {
            text = try await ocr.recognizeText(in: data)
            fromScreenshot = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// Analyzes the message, saves the result, and returns it.
    func analyze(basicModeOnly: Bool, using modelContext: ModelContext) async -> ScamCheck? {
        guard canAnalyze else { return nil }
        isLoading = true
        statusMessage = String(localized: "Analyzing the message...")
        errorMessage = nil

        analyzer.forceFallback = basicModeOnly
        let result = await analyzer.analyze(text)

        let check = ScamCheck(
            inputText: String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(ScamAnalyzer.maxInputLength)),
            riskLevel: result.analysis.riskLevel,
            redFlags: result.analysis.redFlags,
            explanation: result.analysis.explanation,
            advice: result.analysis.advice,
            fromScreenshot: fromScreenshot,
            usedAppleIntelligence: result.usedAppleIntelligence)
        modelContext.insert(check)
        do {
            try modelContext.save()
        } catch {
            errorMessage = String(localized: "The result could not be saved to History.")
        }

        isLoading = false
        return check
    }

    func reset() {
        text = ""
        fromScreenshot = false
        errorMessage = nil
    }
}
