//
//  CategoryPickerPill.swift
//  MyJournal
//

import SwiftUI

struct CategoryPickerPill: View {
    @Binding var category: String

    var body: some View {
        Menu {
            ForEach(JournalCategory.allCases) { categoryOption in
                Button {
                    category = categoryOption.rawValue
                } label: {
                    Label(categoryOption.rawValue, systemImage: JournalVisualStyle.symbolName(for: categoryOption.rawValue))
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: JournalVisualStyle.symbolName(for: category))
                    .font(.caption.weight(.semibold))

                Text(category)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)

                Image(systemName: "chevron.down")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .foregroundStyle(JournalVisualStyle.color(for: category))
            .background(JournalVisualStyle.color(for: category).opacity(0.14), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(JournalVisualStyle.color(for: category).opacity(0.18), lineWidth: 0.6)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Category: \(category)")
    }
}

#Preview {
    @Previewable @State var category = "Personal"
    CategoryPickerPill(category: $category)
        .padding()
}
