//
//  ArchivedEntriesView.swift
//  MyJournal
//

import SwiftUI
import SwiftData

struct ArchivedEntriesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]

    @AppStorage(PreferenceKey.journalTheme) private var themeRawValue = PreferenceDefaults.journalTheme
    @AppStorage(PreferenceKey.hapticsEnabled) private var hapticsEnabled = PreferenceDefaults.hapticsEnabled

    @State private var searchText = ""
    @State private var entryPendingDeletion: JournalEntry?
    @State private var showingDeleteConfirmation = false

    private var theme: JournalTheme {
        JournalTheme(rawValue: themeRawValue) ?? .blue
    }

    private var archivedEntries: [JournalEntry] {
        entries.filter { $0.isArchived }
    }

    private var displayedEntries: [JournalEntry] {
        archivedEntries.filter { entry in
            searchText.isEmpty
                || entry.title.localizedCaseInsensitiveContains(searchText)
                || entry.body.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var emptyState: (String, String, String) {
        if !searchText.isEmpty {
            return ("magnifyingglass", "No matching entries", "Try another search term.")
        }

        return ("archivebox", "Nothing archived", "Entries you archive will appear here.")
    }

    var body: some View {
        List {
            Section {
                headerView
                    .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                    .listRowBackground(Color.clear)
            }

            Section {
                if displayedEntries.isEmpty {
                    EmptyStateView(
                        systemImage: emptyState.0,
                        title: emptyState.1,
                        message: emptyState.2
                    )
                    .frame(maxWidth: .infinity, minHeight: 320)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(displayedEntries) { entry in
                        NavigationLink {
                            EntryDetailView(entry: entry)
                        } label: {
                            EntryRowView(entry: entry, layout: .standard, tint: theme.color)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            Button {
                                restore(entry)
                            } label: {
                                Label("Restore", systemImage: "tray.and.arrow.up")
                            }
                            .tint(.green)
                            .accessibilityLabel("Restore entry")
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                entryPendingDeletion = entry
                                showingDeleteConfirmation = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Button {
                                restore(entry)
                            } label: {
                                Label("Restore", systemImage: "tray.and.arrow.up")
                            }

                            Button(role: .destructive) {
                                entryPendingDeletion = entry
                                showingDeleteConfirmation = true
                            } label: {
                                Label("Delete Permanently", systemImage: "trash")
                            }
                        }
                    }
                    .onDelete { offsets in
                        entryPendingDeletion = offsets.map { displayedEntries[$0] }.first
                        showingDeleteConfirmation = entryPendingDeletion != nil
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Archived")
        .searchable(text: $searchText, prompt: "Search archived entries")
        .confirmationDialog(
            "Delete this archived entry?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Permanently", role: .destructive) {
                if let entryPendingDeletion {
                    delete(entryPendingDeletion)
                }
                entryPendingDeletion = nil
            }

            Button("Cancel", role: .cancel) {
                entryPendingDeletion = nil
            }
        } message: {
            Text("This permanently removes the archived journal entry from SwiftData.")
        }
        .animation(reduceMotion ? nil : .snappy, value: displayedEntries.count)
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Archive")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.color)

                Text("Archived")
                    .font(.largeTitle.bold())

                Text("Review, restore, or permanently delete older entries.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            JournalStatView(
                value: "\(archivedEntries.count)",
                label: archivedEntries.count == 1 ? "Archived Entry" : "Archived Entries",
                systemImage: "archivebox.fill",
                tint: theme.color
            )
        }
    }

    private func restore(_ entry: JournalEntry) {
        HapticFeedback.impact(enabled: hapticsEnabled)
        withStateAnimation {
            entry.isArchived = false
        }
    }

    private func delete(_ entry: JournalEntry) {
        withStateAnimation {
            modelContext.delete(entry)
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
        ArchivedEntriesView()
    }
    .modelContainer(for: JournalEntry.self, inMemory: true)
}
