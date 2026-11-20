//
//  StatusBannerView.swift
//  ScamShield
//

import SwiftUI

struct StatusBannerView: View {
    let isAppleIntelligenceAvailable: Bool
    let isBasicModeOn: Bool

    private var usesAppleIntelligence: Bool {
        isAppleIntelligenceAvailable && !isBasicModeOn
    }

    var body: some View {
        Label {
            Text(message)
                .font(.footnote)
                .foregroundStyle(.primary)
        } icon: {
            Image(systemName: usesAppleIntelligence ? "sparkles" : "list.bullet.clipboard")
                .foregroundStyle(usesAppleIntelligence ? Color.accentColor : Color.orange)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.fill.quaternary, in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }

    private var message: LocalizedStringKey {
        if isBasicModeOn {
            "Basic mode is on. Simple rule checks will be used."
        } else if isAppleIntelligenceAvailable {
            "Apple Intelligence is ready. Checks run on this device."
        } else {
            "Apple Intelligence is not available. Simple rule checks will be used."
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        StatusBannerView(isAppleIntelligenceAvailable: true, isBasicModeOn: false)
        StatusBannerView(isAppleIntelligenceAvailable: false, isBasicModeOn: false)
        StatusBannerView(isAppleIntelligenceAvailable: true, isBasicModeOn: true)
    }
    .padding()
}
