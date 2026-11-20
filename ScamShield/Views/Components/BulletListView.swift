//
//  BulletListView.swift
//  ScamShield
//

import SwiftUI

struct BulletListView: View {
    let items: [String]
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: systemImage)
                        .foregroundStyle(tint)
                        .accessibilityHidden(true)
                    Text(item)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

#Preview {
    BulletListView(items: ["Creates urgency or pressure", "Contains a shortened link"],
                   systemImage: "exclamationmark.triangle.fill",
                   tint: .orange)
        .padding()
}
