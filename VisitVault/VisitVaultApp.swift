//
//  VisitVaultApp.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftUI
import SwiftData

@main
struct VisitVaultApp: App {
    // MARK: - Dependencies

    private let container: ModelContainer
    private let store: VisitStore
    private let syncService: VisitSyncService

    // MARK: - Initialization

    init() {
        do {
            let container = try ModelContainer(for: Visit.self)
            self.container = container
            let store = VisitStore(context: container.mainContext)
            self.store = store
            self.syncService = VisitSyncService(store: store)
        } catch {
            fatalError("Unable to initialize visit storage: \(error)")
        }
    }

    // MARK: - Scene

    var body: some Scene {
        WindowGroup {
            VisitListView(
                viewModel: VisitListViewModel(store: store, syncService: syncService),
                makeLogViewModel: { LogVisitViewModel(store: store) }
            )
        }
        .modelContainer(container)
    }
}
