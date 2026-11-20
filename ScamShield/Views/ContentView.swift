//
//  ContentView.swift
//  ScamShield
//
//  Root of the app: one NavigationStack. Result screens are pushed by value
//  (same pattern as ContentView in week05 MovieFacts).
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeView()
                .navigationDestination(for: ScamCheck.self) { check in
                    ResultView(check: check)
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container())
}
