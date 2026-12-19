//
//  VisitRowView.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftUI

// MARK: - Visit Row

struct VisitRowView: View {
    // MARK: - Properties

    let visit: Visit

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(visit.shopName)
                .font(.headline)

            Text(visit.outcome.rawValue)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if !visit.note.isEmpty {
                Text(visit.note)
                    .font(.subheadline)
            }

            syncDetails
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(uiColor: .systemBackground))
                .overlay {
                    if visit.syncStatus == .pending {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.orange.opacity(0.10))
                    }
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(statusColor.opacity(0.18), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Sync Status

    private var statusColor: Color {
        visit.syncStatus == .synced ? .green : .orange
    }

    private var syncDetails: some View {
        HStack {
            statusBadge

            Spacer()

            Text(visit.createdAt, format: .dateTime.hour().minute())
                .foregroundStyle(.secondary)
                .font(.caption)
        }
    }

    private var statusBadge: some View {
        Label(
            visit.syncStatus.rawValue,
            systemImage: visit.syncStatus == .synced ? "checkmark.circle.fill" : "clock.fill"
        )
        .font(.caption.weight(.semibold))
        .foregroundStyle(statusColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(statusColor.opacity(0.14), in: Capsule())
    }
}

