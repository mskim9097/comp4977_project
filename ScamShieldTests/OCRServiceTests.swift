//
//  OCRServiceTests.swift
//  ScamShieldTests
//

import Foundation
import Testing
@testable import ScamShield

struct OCRServiceTests {

    private final class BundleToken {}

    @Test func readsTextFromScreenshot() async throws {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "scam_sms", withExtension: "png"))
        let text = try await OCRService().recognizeText(in: Data(contentsOf: url))
        #expect(text.localizedCaseInsensitiveContains("URGENT"))
        #expect(text.localizedCaseInsensitiveContains("password"))
    }

    @Test func rejectsDataThatIsNotAnImage() async {
        await #expect(throws: OCRError.self) {
            try await OCRService().recognizeText(in: Data([1, 2, 3]))
        }
    }
}
