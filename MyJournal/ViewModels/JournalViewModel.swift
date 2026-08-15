//
//  JournalViewModel.swift
//  MyJournal
//
//  Acts as the ViewModel in the MVVM architecture. It manages
//  journal presentation logic such as searching, category filtering,
//  sorting, greeting text, empty states, and statistics while SwiftData
//  remains visible as the persistence layer in the views.
//

import Foundation
import Observation

@Observable
final class JournalViewModel {
    // MARK: - UI State

    var searchText = ""
    var selectedCategory = JournalCategoryFilter.all
    var sortOrder = JournalSortOrder.newest
    var showingFavoritesOnly = false

    // MARK: - Filtering and Sorting

    func activeEntries(from entries: [JournalEntry]) -> [JournalEntry] {
        entries.filter { !$0.isArchived }
    }

    func displayedEntries(from entries: [JournalEntry]) -> [JournalEntry] {
        let filteredEntries = activeEntries(from: entries).filter { entry in
            matchesCategory(entry) && matchesFavorite(entry) && matchesSearch(entry)
        }

        switch sortOrder {
        case .newest:
            return filteredEntries
        case .oldest:
            return filteredEntries.reversed()
        }
    }

    func configureDefaultSort(_ rawValue: String) {
        sortOrder = JournalSortOrder(rawValue: rawValue) ?? .newest
    }

    func setCategoryFilter(_ category: JournalCategoryFilter) {
        selectedCategory = category
        showingFavoritesOnly = false
    }

    func toggleFavoritesFilter() {
        showingFavoritesOnly.toggle()
    }

    func symbolName(for category: JournalCategoryFilter) -> String {
        switch category {
        case .all:
            "line.3.horizontal.decrease.circle"
        case .work:
            "briefcase.fill"
        case .personal:
            "person.fill"
        case .school:
            "graduationcap.fill"
        }
    }

    // MARK: - Statistics

    func activeEntryCount(from entries: [JournalEntry]) -> Int {
        activeEntries(from: entries).count
    }

    func favoriteCount(from entries: [JournalEntry]) -> Int {
        activeEntries(from: entries).filter(\.isFavorite).count
    }

    func entriesThisWeek(from entries: [JournalEntry]) -> Int {
        activeEntries(from: entries).filter {
            Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear)
        }.count
    }

    // MARK: - Display Helpers

    var greeting: String {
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

    var sortLabel: String {
        switch sortOrder {
        case .newest:
            return "Newest First"
        case .oldest:
            return "Oldest First"
        }
    }

    var emptyState: JournalEmptyState {
        if !searchText.isEmpty || selectedCategory != .all || showingFavoritesOnly {
            return JournalEmptyState(
                systemImage: "magnifyingglass",
                title: "No matching entries",
                message: "Try another search or category.",
                buttonTitle: nil
            )
        }

        return JournalEmptyState(
            systemImage: "book.closed",
            title: "Your journal is waiting",
            message: "Capture a thought, memory, idea, or moment.",
            buttonTitle: "Create First Entry"
        )
    }

    // MARK: - Private Matching Logic

    private func matchesCategory(_ entry: JournalEntry) -> Bool {
        selectedCategory == .all || entry.category == selectedCategory.rawValue
    }

    private func matchesFavorite(_ entry: JournalEntry) -> Bool {
        !showingFavoritesOnly || entry.isFavorite
    }

    private func matchesSearch(_ entry: JournalEntry) -> Bool {
        searchText.isEmpty
            || entry.title.localizedCaseInsensitiveContains(searchText)
            || entry.body.localizedCaseInsensitiveContains(searchText)
    }
}

struct JournalEmptyState {
    let systemImage: String
    let title: String
    let message: String
    let buttonTitle: String?
}
