//
//  CheckView.swift
//  ScamShield
//
//  The AI feature screen: input (text or screenshot) -> processing -> result.
//

import SwiftUI
import SwiftData
import PhotosUI

struct CheckView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("forceFallback") private var forceFallback = false
    @State private var viewModel = CheckViewModel()
    @State private var pickerItem: PhotosPickerItem?
    @State private var result: ScamCheck?
    @FocusState private var isEditing: Bool

    var body: some View {
        Form {
            Section("Message") {
                TextEditor(text: $viewModel.text)
                    .frame(minHeight: 160)
                    .focused($isEditing)
                    .accessibilityLabel("Message to check")

                HStack {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("Add screenshot", systemImage: "photo.on.rectangle")
                    }
                    Spacer()
                    Text("\(viewModel.text.count) / \(ScamAnalyzer.maxInputLength)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("\(viewModel.text.count) of \(ScamAnalyzer.maxInputLength) characters")
                }

                if viewModel.isTooLong {
                    Label("Only the first \(ScamAnalyzer.maxInputLength) characters will be checked.",
                          systemImage: "scissors")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button {
                    Task {
                        result = await viewModel.analyze(basicModeOnly: forceFallback,
                                                         using: modelContext)
                    }
                } label: {
                    Text("Check this message")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canAnalyze)

                if viewModel.isLoading {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text(viewModel.statusMessage)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            if let error = viewModel.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.circle.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Check a message")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isEditing = false }
            }
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                let data = try? await item.loadTransferable(type: Data.self)
                await viewModel.loadScreenshot(data)
                pickerItem = nil
            }
        }
        .navigationDestination(item: $result) { check in
            ResultView(check: check)
        }
        .onChange(of: result) { _, newValue in
            // Start fresh when the user comes back from the result screen.
            if newValue == nil { viewModel.reset() }
        }
    }
}

#Preview {
    NavigationStack {
        CheckView()
    }
    .modelContainer(PreviewData.container())
}
