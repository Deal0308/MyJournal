//
//  CategoryBadgeView.swift
//  MyJournal
//

import SwiftUI

struct CategoryBadgeView: View {
    let category: String

    private var tint: Color {
        JournalVisualStyle.color(for: category)
    }

    var body: some View {
        Label(category, systemImage: JournalVisualStyle.symbolName(for: category))
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .foregroundStyle(tint)
            .background(tint.opacity(0.14), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(tint.opacity(0.16), lineWidth: 0.5)
            }
            .accessibilityLabel("Category: \(category)")
    }
}

#Preview {
    HStack {
        CategoryBadgeView(category: "Work")
        CategoryBadgeView(category: "Personal")
        CategoryBadgeView(category: "School")
    }
    .padding()
}
