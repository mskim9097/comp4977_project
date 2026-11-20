//
//  RiskBadgeView.swift
//  ScamShield
//

import SwiftUI

struct RiskBadgeView: View {
    let level: RiskLevel
    var isLarge = false

    var body: some View {
        Label {
            Text(level.title)
                .font(isLarge ? .title2.bold() : .subheadline.bold())
                .foregroundStyle(.primary)
        } icon: {
            Image(systemName: level.systemImage)
                .font(isLarge ? .title : .body)
                .foregroundStyle(level.color)
        }
        .padding(.horizontal, isLarge ? 16 : 10)
        .padding(.vertical, isLarge ? 10 : 5)
        .background(level.color.opacity(0.15), in: Capsule())
        .overlay(Capsule().stroke(level.color, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 16) {
        ForEach(RiskLevel.allCases, id: \.self) { level in
            RiskBadgeView(level: level)
            RiskBadgeView(level: level, isLarge: true)
        }
    }
    .padding()
}
