//
//  Item.swift
//  MyJournal
//
//  Created by Michael Deal on 8/13/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
