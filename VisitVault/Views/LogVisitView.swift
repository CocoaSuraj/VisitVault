//
//  LogVisitView.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftUI

struct LogVisitView: View {
    // MARK: - State

    @StateObject var viewModel: LogVisitViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Body

    var body: some View {
        NavigationStack {
            LogVisitForm(viewModel: viewModel)
                .navigationTitle("Log Visit")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbarActions }
                // Dismiss when the ViewModel finishes saving or cancelling.
                .onChange(of: viewModel.shouldDismiss) { _, shouldDismiss in
                    if shouldDismiss {
                        dismiss()
                    }
                }
        }
    }

    // MARK: - Components

    @ToolbarContentBuilder
    private var toolbarActions: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel", action: viewModel.cancel)
                .tint(.red)
                .foregroundStyle(.red)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button("Save", action: viewModel.save)
                .tint(viewModel.canSave ? .green : .gray)
                .foregroundStyle(viewModel.canSave ? Color.green : Color.gray)
                .disabled(!viewModel.canSave)
        }
    }
}

// MARK: - Visit Form

private struct LogVisitForm: View {
    @ObservedObject var viewModel: LogVisitViewModel

    var body: some View {
        Form {
            Section("Visit details") {
                TextField("Shop name", text: $viewModel.shopName)
                    .textContentType(.organizationName)

                Picker("Outcome", selection: $viewModel.outcome) {
                    ForEach(VisitOutcome.allCases) { outcome in
                        Text(outcome.rawValue).tag(outcome)
                    }
                }

                TextField("Note (optional)", text: $viewModel.note, axis: .vertical)
                    .lineLimit(3...6)
            }

            if let message = viewModel.errorMessage {
                Section {
                    Text(message)
                        .foregroundStyle(.red)
                }
            }
        }
    }
}
