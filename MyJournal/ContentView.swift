//
//  ContentView.swift
//  MyJournal
//
//  Created by Michael Deal on 8/13/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        JournalHomeView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: JournalEntry.self, inMemory: true)
}
