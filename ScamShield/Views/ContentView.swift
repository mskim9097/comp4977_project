//
//  ContentView.swift
//  ScamShield
//
//  Root of the app: one NavigationStack driven by one path (same pattern as
//  ContentView in week05 MovieFacts).
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .check:
                        CheckView { check in
                            path.append(.result(check))
                        }
                    case .history:
                        HistoryView()
                    case .howItWorks:
                        HowItWorksView()
                    case .result(let check):
                        ResultView(check: check)
                    }
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container())
}
