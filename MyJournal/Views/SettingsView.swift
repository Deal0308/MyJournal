//
//  SettingsView.swift
//  MyJournal
//

import SwiftUI

struct SettingsView: View {
    @AppStorage(PreferenceKey.journalLayout) private var journalLayout = PreferenceDefaults.journalLayout
    @AppStorage(PreferenceKey.appAppearance) private var appAppearance = PreferenceDefaults.appAppearance
    @AppStorage(PreferenceKey.journalTheme) private var journalTheme = PreferenceDefaults.journalTheme
    @AppStorage(PreferenceKey.journalTextSize) private var journalTextSize = PreferenceDefaults.journalTextSize
    @AppStorage(PreferenceKey.showEntryPreviews) private var showEntryPreviews = PreferenceDefaults.showEntryPreviews
    @AppStorage(PreferenceKey.showFavoriteIndicators) private var showFavoriteIndicators = PreferenceDefaults.showFavoriteIndicators
    @AppStorage(PreferenceKey.hapticsEnabled) private var hapticsEnabled = PreferenceDefaults.hapticsEnabled
    @AppStorage(PreferenceKey.defaultSort) private var defaultSort = PreferenceDefaults.defaultSort
    @AppStorage(PreferenceKey.defaultCategory) private var defaultCategory = PreferenceDefaults.defaultCategory
    @AppStorage(PreferenceKey.showWordCount) private var showWordCount = PreferenceDefaults.showWordCount
    @AppStorage(PreferenceKey.showCharacterCount) private var showCharacterCount = PreferenceDefaults.showCharacterCount
    @AppStorage(PreferenceKey.writingAssistantEnabled) private var writingAssistantEnabled = PreferenceDefaults.writingAssistantEnabled

    @State private var showingResetConfirmation = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var assistantAvailability: WritingAssistantAvailability {
        JournalWritingAssistant.availability
    }

    private var assistantAvailabilityText: String {
        assistantAvailability.isAvailable ? "Available" : "Unavailable"
    }

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Journal Layout", selection: $journalLayout) {
                    ForEach(JournalLayout.allCases) { layout in
                        Label(layout.displayName, systemImage: layout.symbolName)
                            .tag(layout.rawValue)
                    }
                }

                Picker("App Appearance", selection: $appAppearance) {
                    ForEach(AppAppearance.allCases) { appearance in
                        Text(appearance.displayName).tag(appearance.rawValue)
                    }
                }

                Picker("Accent Theme", selection: $journalTheme) {
                    ForEach(JournalTheme.allCases) { theme in
                        HStack {
                            Circle()
                                .fill(theme.color)
                                .frame(width: 12, height: 12)
                            Text(theme.displayName)
                        }
                        .tag(theme.rawValue)
                    }
                }

                Picker("Journal Text Size", selection: $journalTextSize) {
                    ForEach(JournalTextSize.allCases) { size in
                        Text(size.displayName).tag(size.rawValue)
                    }
                }
            }

            Section("Journal") {
                Picker("Default Sort", selection: $defaultSort) {
                    ForEach(JournalSortOrder.allCases) { sortOrder in
                        Text(sortOrder.rawValue).tag(sortOrder.rawValue)
                    }
                }

                Picker("Default Category", selection: $defaultCategory) {
                    ForEach(JournalCategory.allCases) { category in
                        Text(category.rawValue).tag(category.rawValue)
                    }
                }

                Toggle("Show Entry Previews", isOn: $showEntryPreviews)
                Toggle("Show Favorite Indicators", isOn: $showFavoriteIndicators)
            }

            Section("Writing") {
                Toggle("Show Word Count", isOn: $showWordCount)
                Toggle("Show Character Count", isOn: $showCharacterCount)
                Toggle("Enable Writing Assistant", isOn: $writingAssistantEnabled)

                if writingAssistantEnabled {
                    LabeledContent("Apple Intelligence", value: assistantAvailabilityText)
                        .font(.subheadline)
                        .foregroundStyle(assistantAvailability.isAvailable ? .primary : .secondary)
                }

                Toggle("Haptic Feedback", isOn: $hapticsEnabled)
            }

            Section("Data & Privacy") {
                Text("Journal entries are stored locally on this device using SwiftData.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Section("About") {
                LabeledContent("My Journal", value: "Version \(appVersion)")
                LabeledContent("Built With", value: "SwiftUI")
                LabeledContent("Persistence", value: "SwiftData")
                Text("A private SwiftData journal built with SwiftUI.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Section {
                Button("Reset Appearance & Preferences", role: .destructive) {
                    showingResetConfirmation = true
                }
            } footer: {
                Text("Resetting preferences does not delete journal entries.")
            }
        }
        .navigationTitle("Settings")
        .confirmationDialog(
            "Reset Appearance & Preferences?",
            isPresented: $showingResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset Preferences", role: .destructive) {
                resetPreferences()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This restores Journal appearance and preference settings to their defaults. Your journal entries will not be deleted.")
        }
    }

    private func resetPreferences() {
        journalLayout = PreferenceDefaults.journalLayout
        appAppearance = PreferenceDefaults.appAppearance
        journalTheme = PreferenceDefaults.journalTheme
        journalTextSize = PreferenceDefaults.journalTextSize
        showEntryPreviews = PreferenceDefaults.showEntryPreviews
        showFavoriteIndicators = PreferenceDefaults.showFavoriteIndicators
        hapticsEnabled = PreferenceDefaults.hapticsEnabled
        defaultSort = PreferenceDefaults.defaultSort
        defaultCategory = PreferenceDefaults.defaultCategory
        showWordCount = PreferenceDefaults.showWordCount
        showCharacterCount = PreferenceDefaults.showCharacterCount
        writingAssistantEnabled = PreferenceDefaults.writingAssistantEnabled
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
