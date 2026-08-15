//
//  JournalStatView.swift
//  MyJournal
//

import SwiftUI

struct JournalStatView: View {
    let value: String
    let label: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint.opacity(0.9))
                .frame(width: 16)

            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack(spacing: 8) {
        JournalStatView(value: "18", label: "Entries", systemImage: "book.pages", tint: .blue)
        JournalStatView(value: "5", label: "Favorites", systemImage: "star.fill", tint: .blue)
        JournalStatView(value: "3", label: "This Week", systemImage: "calendar", tint: .blue)
    }
    .padding()
}
