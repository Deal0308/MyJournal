//
//  JournalHomeView.swift
//  MyJournal
//

import SwiftUI
import SwiftData

struct JournalHomeView: View {
    @AppStorage(PreferenceKey.appAppearance) private var appearanceRawValue = PreferenceDefaults.appAppearance
    @AppStorage(PreferenceKey.journalTheme) private var themeRawValue = PreferenceDefaults.journalTheme

    private var appearance: AppAppearance {
        AppAppearance(rawValue: appearanceRawValue) ?? .system
    }

    private var theme: JournalTheme {
        JournalTheme(rawValue: themeRawValue) ?? .blue
    }

    var body: some View {
        TabView {
            NavigationStack {
                EntryListView()
            }
            .tabItem {
                Label("Journal", systemImage: "book.closed.fill")
            }

            NavigationStack {
                ArchivedEntriesView()
            }
            .tabItem {
                Label("Archived", systemImage: "archivebox.fill")
            }

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(theme.color)
        .preferredColorScheme(appearance.colorScheme)
    }
}

#Preview {
    JournalHomeView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
