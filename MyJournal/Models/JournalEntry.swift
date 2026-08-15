//
//  JournalEntry.swift
//  MyJournal
//

import Foundation
import SwiftData

@Model
final class JournalEntry {
    var title: String
    var body: String
    var date: Date
    var category: String
    var isFavorite: Bool
    var isArchived: Bool

    init(
        title: String,
        body: String,
        date: Date = .now,
        category: String = JournalCategory.personal.rawValue,
        isFavorite: Bool = false,
        isArchived: Bool = false
    ) {
        self.title = title
        self.body = body
        self.date = date
        self.category = category
        self.isFavorite = isFavorite
        self.isArchived = isArchived
    }
}

enum JournalCategory: String, CaseIterable, Identifiable {
    case work = "Work"
    case personal = "Personal"
    case school = "School"

    var id: String { rawValue }
}

enum JournalCategoryFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case work = "Work"
    case personal = "Personal"
    case school = "School"

    var id: String { rawValue }
}

enum JournalSortOrder: String, CaseIterable, Identifiable {
    case newest = "Newest"
    case oldest = "Oldest"

    var id: String { rawValue }
}
