//
//  Item.swift
//  GroceryList
//
//  Created by Sebastien Lato on 2026-03-07.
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
