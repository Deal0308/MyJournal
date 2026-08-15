//
//  FontSelectionView.swift
//  MyJournal
//

import SwiftUI

struct FontSelectionView: View {
    @AppStorage(PreferenceKey.journalFontStyle) private var journalFontStyle = PreferenceDefaults.journalFontStyle
    @AppStorage(PreferenceKey.journalTextSize) private var journalTextSize = PreferenceDefaults.journalTextSize
    @AppStorage(PreferenceKey.journalTheme) private var journalTheme = PreferenceDefaults.journalTheme

    private let previewText = "Today was a day worth remembering."

    private var selectedStyle: JournalFontStyle {
        JournalFontStyle(rawValue: journalFontStyle) ?? .system
    }

    private var textSize: JournalTextSize {
        JournalTextSize(rawValue: journalTextSize) ?? .standard
    }

    private var theme: JournalTheme {
        JournalTheme(rawValue: journalTheme) ?? .blue
    }

    var body: some View {
        List {
            ForEach(JournalFontCategory.allCases) { category in
                Section(category.rawValue) {
                    ForEach(fontStyles(in: category)) { style in
                        Button {
                            journalFontStyle = style.rawValue
                        } label: {
                            fontRow(for: style)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Select \(style.displayName) journal font")
                    }
                }
            }
        }
        .navigationTitle("Journal Font")
        .navigationBarTitleDisplayMode(.inline)
        .tint(theme.color)
    }

    private func fontStyles(in category: JournalFontCategory) -> [JournalFontStyle] {
        JournalFontStyle.allCases.filter { $0.category == category }
    }

    private func fontRow(for style: JournalFontStyle) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(style.displayName)
                    .font(JournalVisualStyle.journalFont(textSize: textSize, fontStyle: style, usage: .rowTitle))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(previewText)
                    .font(JournalVisualStyle.journalFont(textSize: textSize, fontStyle: style, usage: .preview))
                    .lineSpacing(JournalVisualStyle.lineSpacing(textSize: textSize, fontStyle: style, usage: .preview))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 12)

            if style == selectedStyle {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(theme.color)
                    .accessibilityLabel("Selected")
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        FontSelectionView()
    }
}
