//
//  EmptyVisitsView.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftUI

// MARK: - Empty State

struct EmptyVisitsView: View {
    // MARK: - Body

    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            storefrontIllustration

            VStack(alignment: .center, spacing: 8) {
                Text("No visits yet")
                    .font(.title2.weight(.semibold))

                Text("Tap the + button to log your first shop visit.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .multilineTextAlignment(.center)
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    // MARK: - Illustration

    private var storefrontIllustration: some View {
        ZStack {
            Circle()
                .fill(Color.blue.opacity(0.07))
                .frame(width: 112, height: 112)

            Circle()
                .fill(Color.blue.opacity(0.12))
                .frame(width: 88, height: 88)

            Image(systemName: "storefront.fill")
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(.blue)
        }
        .accessibilityHidden(true)
    }
}

