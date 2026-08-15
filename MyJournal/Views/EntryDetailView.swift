//
//  EntryDetailView.swift
//  MyJournal
//

import SwiftUI
import SwiftData

struct EntryDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Bindable var entry: JournalEntry

    @AppStorage(PreferenceKey.journalTheme) private var themeRawValue = PreferenceDefaults.journalTheme
    @AppStorage(PreferenceKey.journalTextSize) private var textSizeRawValue = PreferenceDefaults.journalTextSize
    @AppStorage(PreferenceKey.journalFontStyle) private var fontStyleRawValue = PreferenceDefaults.journalFontStyle
    @AppStorage(PreferenceKey.hapticsEnabled) private var hapticsEnabled = PreferenceDefaults.hapticsEnabled
    @AppStorage(PreferenceKey.showWordCount) private var showWordCount = PreferenceDefaults.showWordCount
    @AppStorage(PreferenceKey.showCharacterCount) private var showCharacterCount = PreferenceDefaults.showCharacterCount
    @AppStorage(PreferenceKey.writingAssistantEnabled) private var writingAssistantEnabled = PreferenceDefaults.writingAssistantEnabled

    @State private var showingDeleteConfirmation = false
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

    private var categoryColor: Color {
        JournalVisualStyle.color(for: entry.category)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                TextField("Title", text: $entry.title, axis: .vertical)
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

                    TextEditor(text: $entry.body)
                        .font(textSize.editorFont)
                        .lineSpacing(5)
                        .frame(minHeight: 455)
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
                        .accessibilityLabel("Entry body")

                    writingStats
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .background {
            JournalBackgroundView(theme: theme)
        }
        .navigationTitle(entry.isArchived ? "Archived Entry" : "Entry")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    toggleArchiveState()
                } label: {
                    Label(entry.isArchived ? "Restore" : "Archive", systemImage: entry.isArchived ? "tray.and.arrow.up" : "archivebox")
                }
                .accessibilityLabel(entry.isArchived ? "Restore entry" : "Archive entry")

                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityLabel("Delete entry")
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
                bodyText: $entry.body,
                titleText: entry.title,
                theme: theme,
                textSize: textSize,
                fontStyle: fontStyle,
                hapticsEnabled: hapticsEnabled
            )
        }
        .confirmationDialog(
            "Delete this entry?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Entry", role: .destructive) {
                modelContext.delete(entry)
                dismiss()
            }

            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This permanently removes the journal entry from SwiftData.")
        }
        .tint(theme.color)
    }

    private var metadataRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                CategoryPickerPill(category: $entry.category)
                datePill
                Spacer(minLength: 8)
                favoriteButton
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    CategoryPickerPill(category: $entry.category)
                    Spacer(minLength: 8)
                    favoriteButton
                }
                datePill
            }
        }
    }

    private var datePill: some View {
        Label(JournalVisualStyle.displayDate(for: entry.date), systemImage: "calendar")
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
            toggleFavorite()
        } label: {
            Image(systemName: entry.isFavorite ? "star.fill" : "star")
                .font(.headline)
                .foregroundStyle(entry.isFavorite ? JournalVisualStyle.favoriteColor : .secondary)
                .frame(width: 38, height: 38)
                .background(.thinMaterial, in: Circle())
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(entry.isFavorite ? "Remove from favorites" : "Mark as favorite")
    }

    @ViewBuilder
    private var writingStats: some View {
        let wordCount = TextStatistics.wordCount(for: entry.body)
        let characterCount = TextStatistics.characterCount(for: entry.body)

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

    private func toggleFavorite() {
        HapticFeedback.impact(enabled: hapticsEnabled)
        withStateAnimation {
            entry.isFavorite.toggle()
        }
    }

    private func toggleArchiveState() {
        HapticFeedback.impact(enabled: hapticsEnabled)
        withStateAnimation {
            entry.isArchived.toggle()
        }
        if entry.isArchived {
            dismiss()
        }
    }

    private func withStateAnimation(_ changes: () -> Void) {
        if reduceMotion {
            changes()
        } else {
            withAnimation(.snappy) {
                changes()
            }
        }
    }
}

#Preview {
    NavigationStack {
        EntryDetailView(
            entry: JournalEntry(
                title: "Planning Everything I Need to Finish This Weekend",
                body: "Finished everything I needed to get done today and finally had some time to slow down and relax. Tomorrow I want to review the remaining tasks and keep the plan realistic.",
                category: "Personal",
                isFavorite: true
            )
        )
    }
    .modelContainer(for: JournalEntry.self, inMemory: true)
}
