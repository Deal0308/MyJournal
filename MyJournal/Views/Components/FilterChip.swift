//
//  FilterChip.swift
//  MyJournal
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let systemImage: String?
    let isSelected: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption.weight(.semibold))
                        .frame(width: 14)
                }

                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .foregroundStyle(isSelected ? .white : .primary)
            .background {
                Capsule()
                    .fill(isSelected ? tint : Color(.secondarySystemGroupedBackground))
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        FilterChip(title: "All", systemImage: "line.3.horizontal.decrease.circle", isSelected: true, tint: .blue) { }
        FilterChip(title: "Favorites", systemImage: "star.fill", isSelected: false, tint: .blue) { }
    }
    .padding()
}
