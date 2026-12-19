//
//  VisitSyncServiceTests.swift
//  VisitVaultTests
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftData
import XCTest
@testable import VisitVault

final class VisitSyncServiceTests: XCTestCase {
    // MARK: - Sync Tests

    @MainActor
    func testFailedUploadKeepsVisitPending() async throws {
        let fixture = try makeFixture()
        defer { withExtendedLifetime(fixture) {} }

        let now = Date(timeIntervalSince1970: 1_000)

        // 1. The local endpoint fails on the first attempt.
        try await fixture.service.syncPending(now: now)

        // 2. Check that the visit is scheduled for retry.
        XCTAssertEqual(fixture.visit.syncStatus, .pending)
        XCTAssertEqual(fixture.visit.syncAttempts, 1)
        XCTAssertEqual(fixture.visit.nextRetryAt, now.addingTimeInterval(2))
    }

    @MainActor
    func testRetryWaitsUntilScheduledTimeAndThenSyncs() async throws {
        let fixture = try makeFixture()
        defer { withExtendedLifetime(fixture) {} }

        let now = Date(timeIntervalSince1970: 1_000)

        // 1. Trigger the initial failure.
        try await fixture.service.syncPending(now: now)

        // 2. An early retry should leave the visit pending.
        try await fixture.service.syncPending(now: now.addingTimeInterval(1))
        XCTAssertEqual(fixture.visit.syncStatus, .pending)
        XCTAssertEqual(fixture.visit.syncAttempts, 1)

        // 3. The retry succeeds when it becomes due.
        try await fixture.service.syncPending(now: now.addingTimeInterval(2))
        XCTAssertEqual(fixture.visit.syncStatus, .synced)
        XCTAssertEqual(fixture.visit.syncAttempts, 2)
        XCTAssertNil(fixture.visit.nextRetryAt)
    }

    // MARK: - Helpers

    @MainActor
    private func makeFixture() throws -> (container: ModelContainer, service: VisitSyncService, visit: Visit) {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Visit.self, configurations: configuration)
        let store = VisitStore(context: container.mainContext)

        try store.save(shopName: "Corner Shop", outcome: .successful, note: "Visited")
        let visits = try store.pendingVisits()
        let visit = try XCTUnwrap(visits.first)
        let service = VisitSyncService(store: store)

        return (container, service, visit)
    }
}
