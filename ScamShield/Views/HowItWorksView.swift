//
//  HowItWorksView.swift
//  ScamShield
//
//  The visible "How this AI feature works" explanation required by the spec.
//

import SwiftUI

struct HowItWorksView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                step(1, "You give it a message",
                     "Paste the text, or add a screenshot. For a screenshot, the Vision framework reads the text on your device.")
                step(2, "Apple Intelligence reads it",
                     "The on-device language model looks for scam signs such as pressure to act fast, requests for money or passwords, and unknown links.")
                step(3, "You get a clear result",
                     "A risk level, the red flags it found, a short explanation, and safe next steps. The result is saved in History on this device.")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Your privacy")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text("There is no account and no server. Your messages are checked and stored on this device only.")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("If Apple Intelligence is not available")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text("ScamShield falls back to simple rule checks, such as urgent wording, shortened links, and requests for payment. These are less accurate, and the result says so.")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Limits")
                        .font(.headline)
                        .accessibilityAddTraits(.isHeader)
                    Text("No scam check is 100% accurate. It can miss a real scam or flag a safe message. Treat the result as advice, and confirm with the sender through a number or website you already trust.")
                }
            }
            .padding()
        }
        .navigationTitle("How it works")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func step(_ number: Int, _ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(.tint, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        HowItWorksView()
    }
}
