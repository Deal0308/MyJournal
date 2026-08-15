//
//  EntryListView.swift
//  MyJournal
//

import SwiftUI
import SwiftData

struct EntryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]

    @AppStorage(PreferenceKey.journalLayout) private var layoutRawValue = PreferenceDefaults.journalLayout
    @AppStorage(PreferenceKey.journalTheme) private var themeRawValue = PreferenceDefaults.journalTheme
    @AppStorage(PreferenceKey.defaultSort) private var defaultSortRawValue = PreferenceDefaults.defaultSort
    @AppStorage(PreferenceKey.hapticsEnabled) private var hapticsEnabled = PreferenceDefaults.hapticsEnabled

    @State private var searchText = ""
    @State private var selectedCategory = JournalCategoryFilter.all
    @State private var sortOrder = JournalSortOrder.newest
    @State private var showingAddEntry = false
    @State private var showingFavoritesOnly = false
    @State private var entriesPendingDeletion: [JournalEntry] = []
    @State private var showingDeleteConfirmation = false

    private var selectedLayout: JournalLayout {
        JournalLayout(rawValue: layoutRawValue) ?? .standard
    }

    private var theme: JournalTheme {
        JournalTheme(rawValue: themeRawValue) ?? .blue
    }

    private var stateAnimation: Animation? {
        reduceMotion ? nil : .snappy
    }

    private var activeEntries: [JournalEntry] {
        entries.filter { !$0.isArchived }
    }

    private var favoriteCount: Int {
        activeEntries.filter(\.isFavorite).count
    }

    private var entriesThisWeek: Int {
        activeEntries.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear) }.count
    }

    private var displayedEntries: [JournalEntry] {
        let filteredEntries = activeEntries.filter { entry in
            let matchesCategory = selectedCategory == .all || entry.category == selectedCategory.rawValue
            let matchesFavorite = !showingFavoritesOnly || entry.isFavorite
            let matchesSearch = searchText.isEmpty
                || entry.title.localizedCaseInsensitiveContains(searchText)
                || entry.body.localizedCaseInsensitiveContains(searchText)

            return matchesCategory && matchesFavorite && matchesSearch
        }

        switch sortOrder {
        case .newest:
            return filteredEntries
        case .oldest:
            return filteredEntries.reversed()
        }
    }

    private var emptyState: (String, String, String, String?) {
        if !searchText.isEmpty || selectedCategory != .all || showingFavoritesOnly {
            return ("magnifyingglass", "No matching entries", "Try another search or category.", nil)
        }

        return ("book.closed", "Your journal is waiting", "Capture a thought, memory, idea, or moment.", "Create First Entry")
    }

    var body: some View {
        Group {
            switch selectedLayout {
            case .standard, .compact:
                listLayout
            case .cards:
                cardLayout
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Search title or body")
        .sheet(isPresented: $showingAddEntry) {
            AddEntryView()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddEntry = true
                } label: {
                    Label("New Entry", systemImage: "square.and.pencil")
                }
                .accessibilityLabel("Create new journal entry")
            }
        }
        .confirmationDialog(
            deleteDialogTitle,
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(deleteButtonTitle, role: .destructive) {
                deletePendingEntries()
            }

            Button("Cancel", role: .cancel) {
                entriesPendingDeletion.removeAll()
            }
        } message: {
            Text("This permanently removes the selected journal entry from SwiftData.")
        }
        .onAppear {
            sortOrder = JournalSortOrder(rawValue: defaultSortRawValue) ?? .newest
        }
        .onChange(of: defaultSortRawValue) { _, newValue in
            sortOrder = JournalSortOrder(rawValue: newValue) ?? .newest
        }
        .animation(stateAnimation, value: selectedCategory.rawValue)
        .animation(stateAnimation, value: sortOrder.rawValue)
        .animation(stateAnimation, value: showingFavoritesOnly)
        .animation(stateAnimation, value: layoutRawValue)
        .animation(stateAnimation, value: displayedEntries.count)
    }

    private var listLayout: some View {
        List {
            Section {
                headerView
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 12, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section {
                entriesContent
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .transition(.opacity)
    }

    private var cardLayout: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 6)

                if displayedEntries.isEmpty {
                    EmptyStateView(
                        systemImage: emptyState.0,
                        title: emptyState.1,
                        message: emptyState.2,
                        buttonTitle: emptyState.3,
                        action: { showingAddEntry = true }
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                } else {
                    ForEach(displayedEntries) { entry in
                        NavigationLink {
                            EntryDetailView(entry: entry)
                        } label: {
                            JournalCardView(entry: entry, tint: theme.color)
                        }
                        .buttonStyle(PressableCardButtonStyle(reduceMotion: reduceMotion))
                        .contextMenu {
                            entryActions(for: entry)
                        }
                        .padding(.horizontal, 16)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .transition(.opacity)
    }

    @ViewBuilder
    private var entriesContent: some View {
        if displayedEntries.isEmpty {
            EmptyStateView(
                systemImage: emptyState.0,
                title: emptyState.1,
                message: emptyState.2,
                buttonTitle: emptyState.3,
                action: { showingAddEntry = true }
            )
            .frame(maxWidth: .infinity, minHeight: 250)
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 10, trailing: 16))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        } else {
            ForEach(displayedEntries) { entry in
                NavigationLink {
                    EntryDetailView(entry: entry)
                } label: {
                    EntryRowView(entry: entry, layout: selectedLayout, tint: theme.color)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    Button {
                        toggleFavorite(entry)
                    } label: {
                        Label(entry.isFavorite ? "Unfavorite" : "Favorite", systemImage: entry.isFavorite ? "star.slash" : "star.fill")
                    }
                    .tint(theme.color)
                    .accessibilityLabel(entry.isFavorite ? "Unfavorite entry" : "Favorite entry")
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        requestDelete([entry])
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        archive(entry)
                    } label: {
                        Label("Archive", systemImage: "archivebox")
                    }
                    .tint(.blue)
                    .accessibilityLabel("Archive entry")
                }
                .contextMenu {
                    entryActions(for: entry)
                }
            }
            .onDelete { offsets in
                requestDelete(offsets.map { displayedEntries[$0] })
            }
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(theme.color)
                    .tracking(0.8)

                Text("My Journal")
                    .font(.largeTitle.bold())

                Text("Capture your thoughts, ideas, and moments.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 2)

            statsGrid

            VStack(alignment: .leading, spacing: 10) {
                filterBar
                utilityControlRow
            }
        }
    }

    private var statsGrid: some View {
        HStack(spacing: 8) {
            JournalStatView(value: "\(activeEntries.count)", label: "Entries", systemImage: "book.pages", tint: theme.color)
            JournalStatView(value: "\(favoriteCount)", label: "Favorites", systemImage: "star.fill", tint: theme.color)
            JournalStatView(value: "\(entriesThisWeek)", label: "This Week", systemImage: "calendar", tint: theme.color)
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(JournalCategoryFilter.allCases) { category in
                    FilterChip(
                        title: category.rawValue,
                        systemImage: symbolName(for: category),
                        isSelected: selectedCategory == category && !showingFavoritesOnly,
                        tint: theme.color
                    ) {
                        setCategoryFilter(category)
                    }
                }

                FilterChip(
                    title: "Favorites",
                    systemImage: "star.fill",
                    isSelected: showingFavoritesOnly,
                    tint: theme.color
                ) {
                    setFavoritesFilter()
                }
            }
            .padding(.trailing, 20)
            .padding(.vertical, 1)
        }
        .accessibilityLabel("Journal filters")
    }

    private var utilityControlRow: some View {
        HStack(spacing: 10) {
            Menu {
                Picker("Sort", selection: $sortOrder) {
                    Text("Newest First").tag(JournalSortOrder.newest)
                    Text("Oldest First").tag(JournalSortOrder.oldest)
                }
            } label: {
                Label(sortLabel, systemImage: "arrow.up.arrow.down")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color(.secondarySystemGroupedBackground), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Sort order: \(sortLabel)")

            Spacer(minLength: 8)

            Menu {
                Picker("Layout", selection: $layoutRawValue) {
                    ForEach(JournalLayout.allCases) { layout in
                        Label(layout.displayName, systemImage: layout.symbolName)
                            .tag(layout.rawValue)
                    }
                }
            } label: {
                Label(selectedLayout.displayName, systemImage: selectedLayout.symbolName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color(.secondarySystemGroupedBackground), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Layout: \(selectedLayout.displayName)")
        }
        .foregroundStyle(.secondary)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12:
            return "Good morning"
        case 12..<17:
            return "Good afternoon"
        default:
            return "Good evening"
        }
    }

    private var sortLabel: String {
        switch sortOrder {
        case .newest:
            return "Newest First"
        case .oldest:
            return "Oldest First"
        }
    }

    private var deleteDialogTitle: String {
        entriesPendingDeletion.count == 1 ? "Delete this entry?" : "Delete these entries?"
    }

    private var deleteButtonTitle: String {
        entriesPendingDeletion.count == 1 ? "Delete Entry" : "Delete Entries"
    }

    private func symbolName(for category: JournalCategoryFilter) -> String {
        switch category {
        case .all:
            return "line.3.horizontal.decrease.circle"
        case .work:
            return "briefcase.fill"
        case .personal:
            return "person.fill"
        case .school:
            return "graduationcap.fill"
        }
    }

    private func setCategoryFilter(_ category: JournalCategoryFilter) {
        withStateAnimation {
            selectedCategory = category
            showingFavoritesOnly = false
        }
    }

    private func setFavoritesFilter() {
        withStateAnimation {
            showingFavoritesOnly.toggle()
        }
    }

    @ViewBuilder
    private func entryActions(for entry: JournalEntry) -> some View {
        Button {
            toggleFavorite(entry)
        } label: {
            Label(entry.isFavorite ? "Unfavorite" : "Favorite", systemImage: entry.isFavorite ? "star.slash" : "star.fill")
        }

        Button {
            archive(entry)
        } label: {
            Label("Archive", systemImage: "archivebox")
        }

        Button(role: .destructive) {
            requestDelete([entry])
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    private func toggleFavorite(_ entry: JournalEntry) {
        HapticFeedback.impact(enabled: hapticsEnabled)
        withStateAnimation {
            entry.isFavorite.toggle()
        }
    }

    private func archive(_ entry: JournalEntry) {
        HapticFeedback.impact(enabled: hapticsEnabled)
        withStateAnimation {
            entry.isArchived = true
        }
    }

    private func requestDelete(_ entries: [JournalEntry]) {
        entriesPendingDeletion = entries
        showingDeleteConfirmation = true
    }

    private func deletePendingEntries() {
        withStateAnimation {
            for entry in entriesPendingDeletion {
                modelContext.delete(entry)
            }
            entriesPendingDeletion.removeAll()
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

private struct PressableCardButtonStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

#Preview("Journal with Entries") {
    NavigationStack {
        EntryListView()
    }
    .modelContainer(SampleJournalData.container)
}

#Preview("Empty Journal") {
    NavigationStack {
        EntryListView()
    }
    .modelContainer(for: JournalEntry.self, inMemory: true)
}

#Preview("Journal Dark") {
    NavigationStack {
        EntryListView()
    }
    .modelContainer(SampleJournalData.container)
    .preferredColorScheme(.dark)
}

private enum SampleJournalData {
    @MainActor
    static var container: ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: JournalEntry.self, configurations: configuration)
        let context = container.mainContext

        context.insert(JournalEntry(
            title: "A productive day",
            body: "Finished the assignment and finally organized the notes for tomorrow's study session.",
            date: .now,
            category: "Personal",
            isFavorite: true
        ))

        context.insert(JournalEntry(
            title: "Client meeting notes",
            body: "Captured follow-up tasks, design feedback, and a few questions for the next planning session.",
            date: Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now,
            category: "Work"
        ))

        context.insert(JournalEntry(
            title: "Chapter review",
            body: "Reviewed SwiftData predicates, sort descriptors, and how model containers are configured.",
            date: Calendar.current.date(byAdding: .day, value: -3, to: .now) ?? .now,
            category: "School",
            isFavorite: true
        ))

        return container
    }
}
