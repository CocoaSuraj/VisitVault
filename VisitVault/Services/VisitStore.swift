//
//  VisitStore.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import Foundation
import SwiftData

@MainActor
final class VisitStore {
    // MARK: - Dependencies

    private let context: ModelContext

    // MARK: - Initialization

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Saving

    func save(shopName: String, outcome: VisitOutcome, note: String) throws {
        let visit = Visit(shopName: shopName, outcome: outcome, note: note)
        context.insert(visit)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    // MARK: - Fetching

    func todayVisits(now: Date = .now) throws -> [Visit] {
        let start = Calendar.current.startOfDay(for: now)
        let nextDay = Calendar.current.date(byAdding: .day, value: 1, to: start)
        let end = nextDay ?? start
        let descriptor = FetchDescriptor<Visit>(
            predicate: #Predicate { $0.createdAt >= start && $0.createdAt < end },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    func pendingVisits() throws -> [Visit] {
        let pending = VisitSyncStatus.pending.rawValue
        let descriptor = FetchDescriptor<Visit>(
            predicate: #Predicate { $0.syncStatusRawValue == pending },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }

    // MARK: - Sync Changes

    func saveChanges() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
