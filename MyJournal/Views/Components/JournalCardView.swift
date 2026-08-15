//
//  JournalCardView.swift
//  MyJournal
//

import SwiftUI

struct JournalCardView: View {
    let entry: JournalEntry
    let tint: Color

    @AppStorage(PreferenceKey.showEntryPreviews) private var showEntryPreviews = PreferenceDefaults.showEntryPreviews
    @AppStorage(PreferenceKey.showFavoriteIndicators) private var showFavoriteIndicators = PreferenceDefaults.showFavoriteIndicators
    @AppStorage(PreferenceKey.journalTextSize) private var textSizeRawValue = PreferenceDefaults.journalTextSize

    private var textSize: JournalTextSize {
        JournalTextSize(rawValue: textSizeRawValue) ?? .standard
    }

    private var categoryColor: Color {
        JournalVisualStyle.color(for: entry.category)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .center, spacing: 8) {
                CategoryBadgeView(category: entry.category)

                Spacer(minLength: 8)

                Text(JournalVisualStyle.displayDate(for: entry.date))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)

                if showFavoriteIndicators && entry.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(JournalVisualStyle.favoriteColor)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityLabel("Favorite entry")
                }
            }

            VStack(alignment: .leading, spacing: 7) {
                Text(entry.title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                if showEntryPreviews {
                    Text(entry.body)
                        .font(textSize.previewFont)
                        .lineSpacing(3)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                        .transition(.opacity)
                }
            }

            if entry.isArchived {
                Label("Archived", systemImage: "archivebox.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.quaternary, in: Capsule())
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(categoryColor)
                .frame(width: 4)
                .padding(.vertical, 15)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(categoryColor.opacity(0.13), lineWidth: 0.7)
        }
        .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 5)
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    JournalCardView(
        entry: JournalEntry(
            title: "Project notes",
            body: "The next milestone is coming together. I need to review the remaining tasks and organize priorities for tomorrow.",
            category: "Work",
            isFavorite: true
        ),
        tint: .blue
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
