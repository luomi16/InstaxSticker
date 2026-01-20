//
//  Item.swift
//  InstaxSticker
//
//  Created by 罗蜜 on 1/16/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    var imageData: Data

    init(timestamp: Date = Date(), imageData: Data) {
        self.timestamp = timestamp
        self.imageData = imageData
    }
}
