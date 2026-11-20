//
//  RiskLevel+Display.swift
//  ScamShield
//
//  How a risk level looks in the UI. Level is always shown with an icon AND
//  text, never by color alone (accessibility).
//

import SwiftUI

extension RiskLevel {

    var title: LocalizedStringKey {
        switch self {
        case .low: "Low risk"
        case .medium: "Medium risk"
        case .high: "High risk"
        }
    }

    var systemImage: String {
        switch self {
        case .low: "checkmark.shield.fill"
        case .medium: "exclamationmark.triangle.fill"
        case .high: "xmark.octagon.fill"
        }
    }

    var color: Color {
        switch self {
        case .low: .green
        case .medium: .orange
        case .high: .red
        }
    }
}
