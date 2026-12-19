//
//  Visit.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import Foundation
import SwiftData

// MARK: - Visit Values

enum VisitOutcome: String, CaseIterable, Identifiable {
    case successful = "Successful"
    case followUp = "Follow up"
    case closed = "Shop closed"

    var id: String { rawValue }
}

enum VisitSyncStatus: String {
    case pending = "Pending"
    case synced = "Synced"
}

@Model
final class Visit {
    // MARK: - Stored Properties

    @Attribute(.unique) var id: UUID
    var shopName: String
    var outcomeRawValue: String
    var note: String
    var createdAt: Date
    var syncStatusRawValue: String
    var syncAttempts: Int
    var nextRetryAt: Date?

    // MARK: - Initialization

    init(shopName: String, outcome: VisitOutcome, note: String, createdAt: Date = .now) {
        self.id = UUID()
        self.shopName = shopName
        self.outcomeRawValue = outcome.rawValue
        self.note = note
        self.createdAt = createdAt
        self.syncStatusRawValue = VisitSyncStatus.pending.rawValue
        self.syncAttempts = 0
    }

    // MARK: - Computed Properties

    var outcome: VisitOutcome {
        VisitOutcome(rawValue: outcomeRawValue) ?? .followUp
    }

    var syncStatus: VisitSyncStatus {
        VisitSyncStatus(rawValue: syncStatusRawValue) ?? .pending
    }
}
