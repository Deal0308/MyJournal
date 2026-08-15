//
//  MyJournalApp.swift
//  MyJournal
//
//  Created by Michael Deal on 8/13/26.
//

import SwiftUI
import SwiftData

@main
struct MyJournalApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: JournalEntry.self)
    }
}
