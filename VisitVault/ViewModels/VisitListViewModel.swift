//
//  VisitListViewModel.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import Foundation
import Combine

@MainActor
final class VisitListViewModel: ObservableObject {
    // MARK: - Dependencies

    private let store: VisitStore
    private let syncService: VisitSyncService

    // MARK: - View State

    @Published var isShowingLog = false
    @Published private(set) var visits: [Visit] = []
    @Published private(set) var errorMessage: String?

    var todayVisitCount: Int {
        visits.count
    }

    // MARK: - Initialization

    init(store: VisitStore, syncService: VisitSyncService) {
        self.store = store
        self.syncService = syncService
    }
}

// MARK: - Actions

extension VisitListViewModel {
    func showLog() {
        isShowingLog = true
    }

    func logDidDismiss() async {
        refresh()
        await sync()
    }

    func handleSceneActivity(isActive: Bool) async {
        guard isActive else { return }

        refresh()

        // Check pending visits while the app is active.
        while !Task.isCancelled {
            await sync()

            do {
                try await Task.sleep(for: .seconds(2))
            } catch {
                break
            }
        }
    }

    func refresh() {
        do {
            visits = try store.todayVisits()
            errorMessage = nil
        } catch {
            errorMessage = "Could not load visits. Please try again."
        }
    }

    func sync() async {
        do {
            // 1. Sync pending visits.
            try await syncService.syncPending()

            // 2. Refresh the list with the updated statuses.
            refresh()
        } catch {
            errorMessage = "Could not save sync changes. Please try again."
        }
    }
}
