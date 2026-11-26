//
//  HistoryView.swift
//  ScamShield
//
//  Saved checks. Filter by risk level, sort by date.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ScamCheck.createdAt, order: .reverse) private var checks: [ScamCheck]
    @State private var filter: RiskFilter = .all
    @State private var newestFirst = true

    private enum RiskFilter: CaseIterable {
        case all, low, medium, high

        var title: LocalizedStringKey {
            switch self {
            case .all: "All"
            case .low: "Low"
            case .medium: "Medium"
            case .high: "High"
            }
        }

        func matches(_ check: ScamCheck) -> Bool {
            switch self {
            case .all: true
            case .low: check.risk == .low
            case .medium: check.risk == .medium
            case .high: check.risk == .high
            }
        }
    }

    private var visibleChecks: [ScamCheck] {
        let filtered = checks.filter { filter.matches($0) }
        return newestFirst ? filtered : filtered.reversed()
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Risk level", selection: $filter) {
                ForEach(RiskFilter.allCases, id: \.self) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            if visibleChecks.isEmpty {
                ContentUnavailableView(checks.isEmpty ? "No checks yet" : "No matching checks",
                                       systemImage: "tray",
                                       description: Text(checks.isEmpty
                                                         ? "Messages you check will show up here."
                                                         : "Try a different risk level."))
            } else {
                List {
                    ForEach(visibleChecks) { check in
                        NavigationLink(value: Route.result(check)) {
                            HistoryRowView(check: check)
                        }
                    }
                    .onDelete { offsets in
                        let toDelete = offsets.map { visibleChecks[$0] }
                        for check in toDelete {
                            modelContext.delete(check)
                        }
                    }
                }
            }
        }
        .navigationTitle("History")
        .toolbar {
            Menu("Sort", systemImage: "arrow.up.arrow.down") {
                Picker("Sort by date", selection: $newestFirst) {
                    Text("Newest first").tag(true)
                    Text("Oldest first").tag(false)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        HistoryView()
            .navigationDestination(for: Route.self) { route in
                if case .result(let check) = route { ResultView(check: check) }
            }
    }
    .modelContainer(PreviewData.container())
}

#Preview("Empty") {
    NavigationStack {
        HistoryView()
    }
    .modelContainer(for: ScamCheck.self, inMemory: true)
}
