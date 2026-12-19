//
//  LogVisitViewModel.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import Foundation
import Combine

@MainActor
final class LogVisitViewModel: ObservableObject {
    // MARK: - Dependencies

    private let store: VisitStore

    // MARK: - Form State

    @Published var shopName = ""
    @Published var outcome: VisitOutcome = .successful
    @Published var note = ""
    @Published private(set) var errorMessage: String?
    @Published private(set) var shouldDismiss = false

    // MARK: - Initialization

    init(store: VisitStore) {
        self.store = store
    }
}

// MARK: - Validation

extension LogVisitViewModel {
    private var trimmedShopName: String {
        shopName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool {
        !trimmedShopName.isEmpty
    }
}

// MARK: - Actions

extension LogVisitViewModel {
    func cancel() {
        shouldDismiss = true
    }

    func save() {
        // 1. Check that the shop name is valid.
        guard canSave else { return }

        // 2. Remove extra whitespace before saving.
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        // 3. Save locally and close the form only on success.
        do {
            try store.save(
                shopName: trimmedShopName,
                outcome: outcome,
                note: trimmedNote
            )
            errorMessage = nil
            shouldDismiss = true
        } catch {
            errorMessage = "Could not save this visit. Please try again."
        }
    }
}
