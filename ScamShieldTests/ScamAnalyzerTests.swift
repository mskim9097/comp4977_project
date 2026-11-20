//
//  ScamAnalyzerTests.swift
//  ScamShieldTests
//
//  Tests the rule-based fallback only (deterministic). The Foundation Models
//  path depends on the device and is checked by hand.
//

import Testing
@testable import ScamShield

@MainActor
struct ScamAnalyzerTests {

    private func basicAnalyzer() -> ScamAnalyzer {
        let analyzer = ScamAnalyzer()
        analyzer.forceFallback = true
        return analyzer
    }

    @Test func phishingMessageIsHighRisk() async {
        let result = await basicAnalyzer().analyze(
            "URGENT: Your bank account has been suspended. Verify your password at http://bit.ly/secure-login")
        #expect(result.analysis.riskLevel == .high)
        #expect(result.analysis.redFlags.count >= 3)
        #expect(result.usedAppleIntelligence == false)
        #expect(result.fallbackReason != nil)
    }

    @Test func friendlyMessageIsLowRisk() async {
        let result = await basicAnalyzer().analyze("Hi! Are we still meeting for lunch at noon tomorrow?")
        #expect(result.analysis.riskLevel == .low)
        #expect(result.analysis.redFlags.isEmpty)
    }

    @Test func shortKeywordsDoNotMatchInsideOtherWords() async {
        // "first" contains "irs" and "crazy" contains "cra"; neither may raise a flag.
        let result = await basicAnalyzer().analyze("Are we meeting first thing? That movie was crazy.")
        #expect(result.analysis.riskLevel == .low)
    }

    @Test func koreanScamIsHighRisk() async {
        let result = await basicAnalyzer().analyze("[국제발신] 고객님 계좌가 정지되었습니다. 인증번호를 알려주세요 http://bit.ly/abc")
        #expect(result.analysis.riskLevel == .high)
    }

    @Test func oneRedFlagIsMediumRisk() async {
        let result = await basicAnalyzer().analyze("Your parcel is waiting: http://bit.ly/abc")
        #expect(result.analysis.riskLevel == .medium)
    }

    @Test func alwaysGivesAdvice() async {
        let result = await basicAnalyzer().analyze("hello")
        #expect(result.analysis.advice.count == 3)
    }

    @Test func veryLongInputIsHandled() async {
        let long = String(repeating: "Please verify your password now. ", count: 500)
        let result = await basicAnalyzer().analyze(long)
        #expect(result.analysis.riskLevel != .low)
    }
}
