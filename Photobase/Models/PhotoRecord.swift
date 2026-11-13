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
    
    // The image itself is stored in the app's file system.
    // SwiftData stores only the filename needed to retrieve it.
    var imageFileName: String

    
    //var imageData: Data
    var customText: String
    var dateAdded: Date

    init(
        //imageData: Data,
        imageFileName: String,
        customText: String = "None"
    ) {
        self.id = UUID()
        self.imageFileName = imageFileName
        //self.imageData = imageData
        self.customText = customText
        self.dateAdded = Date()
    }
}
