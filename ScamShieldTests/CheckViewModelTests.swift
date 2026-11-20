//
//  CheckViewModelTests.swift
//  ScamShieldTests
//

import Foundation
import SwiftData
import Testing
@testable import ScamShield

@MainActor
struct CheckViewModelTests {

    /// The container must stay alive for as long as its context is used, so return the container.
    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: ScamCheck.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    @Test func cannotAnalyzeEmptyOrBlankText() {
        let viewModel = CheckViewModel()
        #expect(viewModel.canAnalyze == false)
        viewModel.text = "   \n  "
        #expect(viewModel.canAnalyze == false)
        viewModel.text = "Is this a scam?"
        #expect(viewModel.canAnalyze == true)
    }

    @Test func detectsTooLongText() {
        let viewModel = CheckViewModel()
        viewModel.text = String(repeating: "a", count: ScamAnalyzer.maxInputLength + 1)
        #expect(viewModel.isTooLong)
    }

    @Test func analyzeSavesResultToHistory() async throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = CheckViewModel()
        viewModel.text = "URGENT: verify your password at http://bit.ly/x"

        let check = await viewModel.analyze(basicModeOnly: true, using: context)

        #expect(check != nil)
        #expect(check?.risk == .high)
        #expect(check?.usedAppleIntelligence == false)
        let saved = try context.fetch(FetchDescriptor<ScamCheck>())
        #expect(saved.count == 1)
        #expect(viewModel.isLoading == false)
    }

    @Test func analyzeDoesNothingWithoutText() async throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = CheckViewModel()
        let check = await viewModel.analyze(basicModeOnly: true, using: context)
        #expect(check == nil)
        #expect(try context.fetch(FetchDescriptor<ScamCheck>()).isEmpty)
    }

    @Test func missingImageShowsError() async {
        let viewModel = CheckViewModel()
        await viewModel.loadScreenshot(nil)
        #expect(viewModel.errorMessage != nil)
    }

    @Test func resetClearsInput() {
        let viewModel = CheckViewModel()
        viewModel.text = "hello"
        viewModel.fromScreenshot = true
        viewModel.reset()
        #expect(viewModel.text.isEmpty)
        #expect(viewModel.fromScreenshot == false)
    }
}
