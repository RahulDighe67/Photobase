//
//  PhotoLibraryService.swift
//  Photobase
//
//  Created by Rahul on 11/12/26.
//


import Foundation
import PhotosUI
import SwiftData
import SwiftUI
import UIKit

@MainActor
enum PhotoLibraryService {
    /// Imports selected PhotosPickerItems into SwiftData and returns the first error message if any occur.
    static func importPhotos(
        _ items: [PhotosPickerItem],
        into modelContext: ModelContext
    ) async -> String? {
        var errorMessage: String?

        for item in items {
            do {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    errorMessage = "The selected photo could not be loaded."
                    continue
                }

                guard UIImage(data: data) != nil else {
                    errorMessage = "The selected file is not a valid image."
                    continue
                }

                let record = PhotoRecord(
                    imageData: data,
                    customText: "None"
                )

                modelContext.insert(record)
                try modelContext.save()
            } catch {
                errorMessage = "Photo import failed: \(error.localizedDescription)"
            }
        }

        return errorMessage
    }

    /// Deletes a single PhotoRecord from SwiftData.
    static func deletePhoto(
        _ photo: PhotoRecord,
        from modelContext: ModelContext
    ) throws {
        modelContext.delete(photo)
        try modelContext.save()
    }

    /// Deletes multiple PhotoRecords from SwiftData in one save operation.
    static func deletePhotos(
        _ photosToDelete: [PhotoRecord],
        from modelContext: ModelContext
    ) throws {
        for photo in photosToDelete {
            modelContext.delete(photo)
        }
        try modelContext.save()
    }
}
