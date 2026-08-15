//
//  ContentView.swift
//  MyJournal
//
//  Serves as the lightweight root view and displays the main JournalHomeView.
//
//  Created by Michael Deal on 8/13/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        JournalHomeView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
