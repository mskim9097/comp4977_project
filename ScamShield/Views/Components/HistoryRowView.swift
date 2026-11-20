//
//  HistoryRowView.swift
//  ScamShield
//

import SwiftUI

struct HistoryRowView: View {
    let check: ScamCheck

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                RiskBadgeView(level: check.risk)
                Spacer()
                if check.fromScreenshot {
                    Image(systemName: "photo")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("From a screenshot")
                }
            }
            Text(check.inputText)
                .lineLimit(2)
                .font(.subheadline)
            Text(check.createdAt, format: .dateTime.month().day().hour().minute())
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List(ScamCheck.samples()) { check in
        HistoryRowView(check: check)
    }
}
