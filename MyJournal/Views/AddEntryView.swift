//
//  AddEntryView.swift
//  MyJournal
//

import SwiftUI
import SwiftData

struct AddEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @AppStorage(PreferenceKey.defaultCategory) private var defaultCategoryRawValue = PreferenceDefaults.defaultCategory
    @AppStorage(PreferenceKey.journalTheme) private var themeRawValue = PreferenceDefaults.journalTheme
    @AppStorage(PreferenceKey.journalTextSize) private var textSizeRawValue = PreferenceDefaults.journalTextSize
    @AppStorage(PreferenceKey.journalFontStyle) private var fontStyleRawValue = PreferenceDefaults.journalFontStyle
    @AppStorage(PreferenceKey.hapticsEnabled) private var hapticsEnabled = PreferenceDefaults.hapticsEnabled
    @AppStorage(PreferenceKey.showWordCount) private var showWordCount = PreferenceDefaults.showWordCount
    @AppStorage(PreferenceKey.showCharacterCount) private var showCharacterCount = PreferenceDefaults.showCharacterCount
    @AppStorage(PreferenceKey.writingAssistantEnabled) private var writingAssistantEnabled = PreferenceDefaults.writingAssistantEnabled

    @State private var title = ""
    @State private var entryBody = ""
    @State private var category = JournalCategory.personal
    @State private var isFavorite = false
    @State private var showingWritingAssistant = false

    @FocusState private var focusedField: Field?

    private enum Field {
        case title
        case body
    }

    private var theme: JournalTheme {
        JournalTheme(rawValue: themeRawValue) ?? .blue
    }

    private var textSize: JournalTextSize {
        JournalTextSize(rawValue: textSizeRawValue) ?? .standard
    }

    private var fontStyle: JournalFontStyle {
        JournalFontStyle(rawValue: fontStyleRawValue) ?? .system
    }

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedBody: String {
        entryBody.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        !trimmedTitle.isEmpty && !trimmedBody.isEmpty
    }

    private var categoryColor: Color {
        JournalVisualStyle.color(for: category.rawValue)
    }

    private var categoryBinding: Binding<String> {
        Binding {
            category.rawValue
        } set: { newValue in
            category = JournalCategory(rawValue: newValue) ?? .personal
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    TextField("Title", text: $title, axis: .vertical)
                        .font(.largeTitle.bold())
                        .lineLimit(1...4)
                        .textInputAutocapitalization(.sentences)
                        .submitLabel(.next)
                        .focused($focusedField, equals: .title)
                        .onSubmit {
                            focusedField = .body
                        }
                        .padding(.top, 8)
                        .accessibilityLabel("Entry title")

                    metadataRow

                    VStack(alignment: .leading, spacing: 9) {
                        if writingAssistantEnabled {
                            assistantButton
                        }

                        TextEditor(text: $entryBody)
                            .font(textSize.editorFont)
                            .lineSpacing(5)
                            .frame(minHeight: 430)
                            .padding(16)
                            .scrollContentBackground(.hidden)
                            .background(Color(.secondarySystemGroupedBackground).opacity(0.92), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(alignment: .top) {
                                RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(categoryColor.opacity(0.75))
                                    .frame(height: 3)
                                    .padding(.horizontal, 18)
                                    .padding(.top, 1)
                            }
                            .overlay {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(categoryColor.opacity(0.13), lineWidth: 0.8)
                            }
                            .focused($focusedField, equals: .body)
                            .overlay(alignment: .topLeading) {
                                if entryBody.isEmpty {
                                    Text("Write your thoughts here...")
                                        .font(textSize.editorFont)
                                        .foregroundStyle(.tertiary)
                                        .padding(.top, 24)
                                        .padding(.leading, 21)
                                        .allowsHitTesting(false)
                                }
                            }
                            .accessibilityLabel("Journal entry body")

                        writingStats
                    }

                    if !canSave {
                        Label("Title and journal entry are required.", systemImage: "info.circle")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, -4)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .background {
                JournalBackgroundView(theme: theme)
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEntry()
                    }
                    .disabled(!canSave)
                }

                ToolbarItemGroup(placement: .keyboard) {
                    if focusedField != nil {
                        Spacer()
                        Button("Done") {
                            focusedField = nil
                        }
                    }
                }
            }
            .sheet(isPresented: $showingWritingAssistant) {
                WritingAssistantView(
                    bodyText: $entryBody,
                    titleText: title,
                    theme: theme,
                    textSize: textSize,
                    fontStyle: fontStyle,
                    hapticsEnabled: hapticsEnabled
                )
            }
            .onAppear {
                category = JournalCategory(rawValue: defaultCategoryRawValue) ?? .personal
                focusedField = .title
            }
        }
        .tint(theme.color)
    }

    private var metadataRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                CategoryPickerPill(category: categoryBinding)
                datePill
                Spacer(minLength: 8)
                favoriteButton
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    CategoryPickerPill(category: categoryBinding)
                    Spacer(minLength: 8)
                    favoriteButton
                }
                datePill
            }
        }
    }

    private var datePill: some View {
        Label(Date.now.formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(.thinMaterial, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(Color.primary.opacity(0.05), lineWidth: 0.5)
            }
    }

    private var assistantButton: some View {
        Button {
            showingWritingAssistant = true
        } label: {
            Label("Assist", systemImage: "sparkles")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color(.secondarySystemGroupedBackground), in: Capsule())
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.color)
        .accessibilityLabel("Open Writing Assistant")
    }

    private var favoriteButton: some View {
        Button {
            withAnimation(reduceMotion ? nil : .snappy) {
                isFavorite.toggle()
            }
            HapticFeedback.impact(enabled: hapticsEnabled)
        } label: {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .font(.headline)
                .foregroundStyle(isFavorite ? JournalVisualStyle.favoriteColor : .secondary)
                .frame(width: 38, height: 38)
                .background(.thinMaterial, in: Circle())
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Mark as favorite")
    }

    @ViewBuilder
    private var writingStats: some View {
        let wordCount = TextStatistics.wordCount(for: entryBody)
        let characterCount = TextStatistics.characterCount(for: entryBody)

        if showWordCount || showCharacterCount {
            Text(statisticsText(wordCount: wordCount, characterCount: characterCount))
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .transition(.opacity)
        }
    }

    private func statisticsText(wordCount: Int, characterCount: Int) -> String {
        var parts: [String] = []

        if showWordCount {
            parts.append("\(wordCount) \(wordCount == 1 ? "word" : "words")")
        }

        if showCharacterCount {
            parts.append("\(characterCount) \(characterCount == 1 ? "character" : "characters")")
        }

        return parts.joined(separator: " • ")
    }

    private func saveEntry() {
        guard canSave else { return }

        let entry = JournalEntry(
            title: trimmedTitle,
            body: trimmedBody,
            category: category.rawValue,
            isFavorite: isFavorite
        )

        modelContext.insert(entry)
        HapticFeedback.success(enabled: hapticsEnabled)
        dismiss()
    }
}

#Preview {
    AddEntryView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
