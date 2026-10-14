//
//  Item.swift
//  Lain_Via_Catholic_App_Design_2026
//
//  Created by Jacob Ignatius Lain on 10/14/26.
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
