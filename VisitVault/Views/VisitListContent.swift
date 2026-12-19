//
//  VisitListContent.swift
//  VisitVault
//
//  Created by Suraj Rautela on 19/12/26.
//

import SwiftUI

struct VisitListContent: View {
    // MARK: - Properties

    let visits: [Visit]

    // MARK: - Body

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(visits) { visit in
                    VisitRowView(visit: visit)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 84)
        }
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .systemBackground))
    }
}
