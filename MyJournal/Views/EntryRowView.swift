//
//  EntryRowView.swift
//  MyJournal
//

import SwiftUI

struct EntryRowView: View {
    let entry: JournalEntry
    var layout: JournalLayout = .standard
    var tint: Color = .accentColor

    @AppStorage(PreferenceKey.showEntryPreviews) private var showEntryPreviews = PreferenceDefaults.showEntryPreviews
    @AppStorage(PreferenceKey.showFavoriteIndicators) private var showFavoriteIndicators = PreferenceDefaults.showFavoriteIndicators
    @AppStorage(PreferenceKey.journalTextSize) private var textSizeRawValue = PreferenceDefaults.journalTextSize

    private var textSize: JournalTextSize {
        JournalTextSize(rawValue: textSizeRawValue) ?? .standard
    }

    private var isCompact: Bool {
        layout == .compact
    }

    private var categoryColor: Color {
        JournalVisualStyle.color(for: entry.category)
    }

    var body: some View {
        HStack(spacing: 13) {
            categoryAccent

            VStack(alignment: .leading, spacing: isCompact ? 6 : 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(entry.title)
                        .font(isCompact ? .subheadline.weight(.semibold) : .headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(isCompact ? 1 : 2)

                    Spacer(minLength: 8)

                    if showFavoriteIndicators && entry.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(JournalVisualStyle.favoriteColor)
                            .contentTransition(.symbolEffect(.replace))
                            .accessibilityLabel("Favorite entry")
                    }
                }

                if showEntryPreviews && !isCompact {
                    Text(entry.body)
                        .font(textSize.previewFont)
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .lineLimit(2)
                        .transition(.opacity)
                }

                HStack(alignment: .center, spacing: 8) {
                    CategoryBadgeView(category: entry.category)

                    if entry.isArchived {
                        Label("Archived", systemImage: "archivebox.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.quaternary, in: Capsule())
                    }

                    Spacer(minLength: 8)

                    Text(JournalVisualStyle.displayDate(for: entry.date))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, isCompact ? 10 : 13)
        .padding(.horizontal, 13)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(categoryColor.opacity(0.12), lineWidth: 0.7)
        }
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var categoryAccent: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(categoryColor)
            .frame(width: 4)
            .opacity(0.85)
    }
}

#Preview {
    VStack(spacing: 16) {
        EntryRowView(
            entry: JournalEntry(
                title: "A productive day",
                body: "Finished everything I needed to get done today and finally had some time to slow down and relax.",
                category: "Personal",
                isFavorite: true
            ),
            layout: .standard,
            tint: .blue
        )

        EntryRowView(
            entry: JournalEntry(
                title: "SwiftData",
                body: "Today I worked with @Query, modelContext, and SwiftData persistence in my journal application.",
                category: "School"
            ),
            layout: .compact,
            tint: .blue
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
