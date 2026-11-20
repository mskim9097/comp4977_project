//
//  ModelTests.swift
//  ScamShieldTests
//

import Testing
@testable import ScamShield

struct ModelTests {

    @Test func riskLevelRoundTripsThroughStoredString() {
        for level in RiskLevel.allCases {
            let check = ScamCheck(inputText: "x", riskLevel: level, redFlags: [], explanation: "", advice: [],
                                  fromScreenshot: false, usedAppleIntelligence: true)
            #expect(check.risk == level)
        }
    }

    @Test func unknownStoredRiskFallsBackToMedium() {
        let check = ScamCheck.sample(.low)
        check.riskLevel = "garbage"
        #expect(check.risk == .medium)
    }
}
