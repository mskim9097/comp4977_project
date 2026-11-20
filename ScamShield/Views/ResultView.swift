//
//  ResultView.swift
//  ScamShield
//

import SwiftUI

struct ResultView: View {
    let check: ScamCheck

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                RiskBadgeView(level: check.risk, isLarge: true)

                Text(check.explanation)
                    .font(.body)

                if !check.redFlags.isEmpty {
                    section("Red flags") {
                        BulletListView(items: check.redFlags,
                                       systemImage: "exclamationmark.triangle.fill",
                                       tint: .orange)
                    }
                }

                section("What you can do") {
                    BulletListView(items: check.advice,
                                   systemImage: "checkmark.circle.fill",
                                   tint: .green)
                }

                if !check.usedAppleIntelligence {
                    Label("This result comes from simple rule checks, not Apple Intelligence, so it may miss things.",
                          systemImage: "list.bullet.clipboard")
                        .font(.footnote)
                }

                DisclosureGroup("Message that was checked") {
                    Text(check.inputText)
                        .font(.callout)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding(.top, 4)
                }

                Label("This result is advice only. No scam check is 100% accurate. When in doubt, contact the sender through a number or website you already trust.",
                      systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Result")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section<Content: View>(_ title: LocalizedStringKey,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }
}

#Preview("High risk") {
    NavigationStack {
        ResultView(check: .sample(.high))
    }
}

#Preview("Basic mode, medium") {
    NavigationStack {
        ResultView(check: .sample(.medium))
    }
}
