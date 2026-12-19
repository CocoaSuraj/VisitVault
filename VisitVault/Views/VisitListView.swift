//
//  VisitListView.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftData
import SwiftUI

struct VisitListView: View {
    // MARK: - Dependencies

    @StateObject var viewModel: VisitListViewModel
    let makeLogViewModel: () -> LogVisitViewModel

    // MARK: - State

    @Environment(\.scenePhase) private var scenePhase

    // MARK: - Body

    var body: some View {
        NavigationStack {
            visitContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(uiColor: .systemBackground).ignoresSafeArea())
                .navigationTitle("Today's Visits")
                .toolbarBackground(headerBackground, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .overlay(alignment: .bottomTrailing) {
                    addVisitButton
                        .padding(20)
                }
                // Refresh the list after the log sheet closes.
                .sheet(isPresented: $viewModel.isShowingLog, onDismiss: {
                    Task { await viewModel.logDidDismiss() }
                }) {
                    LogVisitView(viewModel: makeLogViewModel())
                }
                // Resume sync when the app becomes active.
                .task(id: scenePhase) {
                    await viewModel.handleSceneActivity(isActive: scenePhase == .active)
                }
        }
    }

    // MARK: - Components

    @ViewBuilder
    private var visitContent: some View {
        if let errorMessage = viewModel.errorMessage {
            errorView(message: errorMessage)
        } else if viewModel.visits.isEmpty {
            EmptyVisitsView()
        } else {
            VStack(alignment: .leading, spacing: 0) {
                visitCountHeader
                VisitListContent(visits: viewModel.visits)
            }
        }
    }

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Unable to load visits", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("Retry", action: viewModel.refresh)
        }
    }

    private var visitCountHeader: some View {
        let count = viewModel.todayVisitCount
        let visitText = count == 1 ? "visit today" : "visits today"

        return Text("\(count) \(visitText)")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(headerBackground)
    }

    private var headerBackground: Color {
        Color(uiColor: UIColor { traits in
            if traits.userInterfaceStyle == .dark {
                return UIColor(red: 0.10, green: 0.19, blue: 0.30, alpha: 1)
            }

            return UIColor(red: 0.87, green: 0.93, blue: 1.0, alpha: 1)
        })
    }

    private var addVisitButton: some View {
        Button(action: viewModel.showLog) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(.blue, in: Circle())
                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Log Visit")
    }
}

// MARK: - Preview

#Preview("Empty Home") {
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)

    if let container = try? ModelContainer(for: Visit.self, configurations: configuration) {
        let store = VisitStore(context: container.mainContext)
        let syncService = VisitSyncService(store: store)
        let viewModel = VisitListViewModel(store: store, syncService: syncService)

        VisitListView(
            viewModel: viewModel,
            makeLogViewModel: { LogVisitViewModel(store: store) }
        )
        .modelContainer(container)
    } else {
        Text("Unable to load preview storage.")
    }
}
