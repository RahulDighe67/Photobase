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
            var savedFileName: String?
            do {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    errorMessage = "The selected photo could not be loaded."
                    continue
                }

                guard UIImage(data: data) != nil else {
                    errorMessage = "The selected file is not a valid image."
                    continue
                }

                let fileName = try PhotoStorage.saveImageData(data)
                savedFileName = fileName

                let record = PhotoRecord(
                    imageFileName: fileName,
                    customText: "None"
                )

                modelContext.insert(record)
                do {
                    try modelContext.save()
                } catch {
                    // Keep SwiftData and the file system consistent if saving fails.
                    modelContext.delete(record)
                    try? PhotoStorage.deleteImage(named: fileName)
                    throw error
                }
            } catch {
                // If an error occurred after the file was written, remove that file.
                if let savedFileName {
                    try? PhotoStorage.deleteImage(named: savedFileName)
                }
                
                errorMessage = "Photo import failed: \(error.localizedDescription)"
            }
        }

        return errorMessage
    }

    
    /// Deletes a single PhotoRecord and then its corresponding image file.
    static func deletePhoto(
        _ photo: PhotoRecord,
        from modelContext: ModelContext
    ) throws {
        let fileName = photo.imageFileName

        modelContext.delete(photo)
        try modelContext.save()

        // The record is already deleted if file cleanup fails.
        try PhotoStorage.deleteImage(named: fileName)
    }
    
    /// Deletes multiple PhotoRecords in one SwiftData save operation,
    /// then removes their corresponding image files.
    static func deletePhotos(
        _ photosToDelete: [PhotoRecord],
        from modelContext: ModelContext
    ) throws {
        let fileNames = photosToDelete.map(\.imageFileName)

        for photo in photosToDelete {
            modelContext.delete(photo)
        }

        try modelContext.save()

        // SwiftData deletion succeeded. Attempt cleanup for every image,
        // even if one file cannot be removed.
        var cleanupErrors: [String] = []

        for fileName in fileNames {
            do {
                try PhotoStorage.deleteImage(named: fileName)
            } catch {
                cleanupErrors.append("\(fileName): \(error.localizedDescription)")
            }
        }

        if !cleanupErrors.isEmpty {
            throw PhotoStorageError.imageCleanupFailed(cleanupErrors)
        }
    }
}
