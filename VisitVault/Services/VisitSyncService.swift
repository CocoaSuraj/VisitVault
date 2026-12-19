//
//  VisitSyncService.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import Foundation

// MARK: - Upload Payload

struct VisitPayload: Sendable {
    let id: UUID
    let shopName: String
    let outcome: String
    let note: String
    let createdAt: Date

    @MainActor
    init(visit: Visit) {
        id = visit.id
        shopName = visit.shopName
        outcome = visit.outcomeRawValue
        note = visit.note
        createdAt = visit.createdAt
    }
}

// MARK: - Endpoint

protocol VisitSyncEndpoint: Sendable {
    func upload(_ visit: VisitPayload, attempt: Int) async throws
}

// A predictable stub: the first upload fails, then the retry succeeds.
struct LocalVisitEndpoint: VisitSyncEndpoint {
    enum Failure: Error { case temporarilyUnavailable }

    func upload(_ visit: VisitPayload, attempt: Int) async throws {
        if attempt == 1 {
            throw Failure.temporarilyUnavailable
        }
    }
}

// MARK: - Sync Service

@MainActor
final class VisitSyncService {
    // MARK: - Dependencies

    private let store: VisitStore
    private let endpoint: any VisitSyncEndpoint

    // MARK: - State

    private var isSyncing = false

    // MARK: - Initialization

    init(store: VisitStore, endpoint: (any VisitSyncEndpoint)? = nil) {
        self.store = store
        self.endpoint = endpoint ?? LocalVisitEndpoint()
    }

    // MARK: - Actions

    func syncPending(now: Date = .now) async throws {
        guard !isSyncing else { return }

        isSyncing = true
        defer { isSyncing = false }

        let pendingVisits = try store.pendingVisits()

        for visit in pendingVisits {
            if let nextRetryAt = visit.nextRetryAt, nextRetryAt > now {
                continue
            }

            await upload(visit, now: now)
            try store.saveChanges()
        }
    }

    private func upload(_ visit: Visit, now: Date) async {
        let attempt = visit.syncAttempts + 1
        let payload = VisitPayload(visit: visit)

        do {
            try await endpoint.upload(payload, attempt: attempt)
            visit.syncStatusRawValue = VisitSyncStatus.synced.rawValue
            visit.nextRetryAt = nil
        } catch {
            let delay = retryDelay(for: attempt)
            visit.nextRetryAt = now.addingTimeInterval(delay)
        }

        visit.syncAttempts = attempt
    }

    private func retryDelay(for attempt: Int) -> TimeInterval {
        let cappedAttempt = min(attempt, 6)
        let delay = pow(2.0, Double(cappedAttempt))
        return min(delay, 60.0)
    }
}
