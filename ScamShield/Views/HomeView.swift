//
//  HomeView.swift
//  ScamShield
//

import SwiftUI
import FoundationModels

struct HomeView: View {
    @AppStorage("forceFallback") private var forceFallback = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                    Text("Got a suspicious message?")
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text("Paste it or add a screenshot. ScamShield checks it on your device.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 8)

                StatusBannerView(isAppleIntelligenceAvailable: SystemLanguageModel.default.isAvailable,
                                 isBasicModeOn: forceFallback)

                NavigationLink {
                    CheckView()
                } label: {
                    ActionCardView(title: "Check a message",
                                   subtitle: "Paste text or add a screenshot",
                                   systemImage: "magnifyingglass")
                }

                NavigationLink {
                    HistoryView()
                } label: {
                    ActionCardView(title: "History",
                                   subtitle: "See your earlier checks",
                                   systemImage: "clock.arrow.circlepath")
                }

                NavigationLink {
                    HowItWorksView()
                } label: {
                    ActionCardView(title: "How this AI feature works",
                                   subtitle: "What happens to your message",
                                   systemImage: "questionmark.circle")
                }

                Toggle("Basic mode (no Apple Intelligence)", isOn: $forceFallback)
                    .padding(.top, 8)
            }
            .buttonStyle(.plain)
            .padding()
        }
        .navigationTitle("ScamShield")
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
