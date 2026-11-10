//
//  PhotoRecord.swift
//  Photobase
//
//  Created by Rahul on 11/7/26.
//
import Foundation
import SwiftData

// refactor PhotoRecord as struct not a class

@Model
final class PhotoRecord {
    var id: UUID
    var imageData: Data
    var customText: String
    var dateAdded: Date

    init(
        imageData: Data,
        customText: String = "None"
    ) {
        self.id = UUID()
        self.imageData = imageData
        self.customText = customText
        self.dateAdded = Date()
    }
}
