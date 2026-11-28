//
//  PhotoLibraryController.swift
//  Photobase
//
//  Created by Rahul on 11/12/26.
//


import Foundation       // Provides Data and other foundational types.
import PhotosUI         // Provides PhotosPickerItem for accessing selected photos.
import SwiftData        // Provides ModelContext for inserting and deleting
                        // PhotoRecord objects.
import SwiftUI          // Provides SwiftUI-related types used by the app.
import UIKit            // Provides UIImage so we can validate image data.


@MainActor
// Keeps this service's operations on the main actor.
// This is appropriate here because the service interacts with the SwiftData model context
// supplied by the UI and updates model objects used by SwiftUI.
enum PhotoLibraryController {

    // MARK: - Import Photos

    // Imports each selected photo into two places:
    // 1. The image bytes are written to the app's file system by PhotoStorage.
    // 2. A PhotoRecord containing the image filename and other metadata is saved by SwiftData.
    //
    // Returns nil if every item imports successfully.
    // If an item fails, returns an error message. Because the loop continues,
    // a later failure can replace an earlier error message.
    static func importPhotos(
        _ items: [PhotosPickerItem],       // The photos selected by the user in PhotosPicker.
        into modelContext: ModelContext   // SwiftData context used to manage PhotoRecord objects.
    ) async -> String? {                   // async is needed because loading picker data is asynchronous.

        var errorMessage: String?          // Holds an error message; nil means no error has occurred.

        // Process the selected photos one at a time.
        for item in items {

            // Keep track of the filename after the image is successfully written.
            // This lets the catch block remove the file if a later step fails.
            var savedFileName: String?

            do {
                // Ask PhotosPickerItem to load the selected photo as raw Data.
                // loadTransferable is asynchronous and can throw an error.
                // The guard also handles the case where it returns nil.
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    errorMessage = "The selected photo could not be loaded."
                    continue                 // Skip this item and try the next selected photo.
                }

                // Attempt to create a UIImage from the loaded bytes.
                // If this returns nil, the data is not a supported/valid image.
                guard UIImage(data: data) != nil else {
                    errorMessage = "The selected file is not a valid image."
                    continue                 // Do not save invalid image data.
                }

                // Save the actual image bytes in the app's PhotoImages directory.
                // PhotoStorage returns the filename (not the full file path).
                let fileName = try PhotoStorage.saveImageData(data)
                savedFileName = fileName     // Remember the filename in case a later operation fails.

                // Create the SwiftData model object.
                // The model stores the filename that points to the image file;
                // it does not store the image bytes themselves.
                let record = PhotoRecord(
                    imageFileName: fileName,
                    customText: "None"       // Assign the default text to a newly imported photo.
                )

                // Register this new PhotoRecord with SwiftData's ModelContext.
                // The context tracks the insertion until save() commits it to persistent storage.
                modelContext.insert(record)

                do {
                    // Commit the new PhotoRecord to SwiftData.
                    // The image file was already written by PhotoStorage above.
                    try modelContext.save()
                } catch {
                    // SwiftData could not save the record.
                    // Remove the pending model object from the context.
                    modelContext.delete(record)

                    // Try to remove the image file too, so it is not left behind without a record.
                    // try? intentionally ignores a cleanup error here.
                    try? PhotoStorage.deleteImage(named: fileName)

                    // Pass the original SwiftData save error to the outer catch block.
                    throw error
                }

            } catch {
                // Handles failures from loading, validating, writing, or saving this photo.
                // If a filename was recorded, an image file may have been created;
                // try to remove it so an unsuccessful import does not leave an orphan file.
                //
                // Note: if modelContext.save() failed, the inner catch already tried this cleanup.
                // This second attempt is harmless because PhotoStorage treats a missing file as deleted.
                if let savedFileName {
                    try? PhotoStorage.deleteImage(named: savedFileName)
                }

                // Convert the error into a message that ContentView can show to the user.
                errorMessage = "Photo import failed: \(error.localizedDescription)"
            }
        }

        // Return the last error message encountered, or nil if no error occurred.
        return errorMessage
    }

    // MARK: - Delete One Photo

    // Deletes one photo's SwiftData record and its associated image file.
    static func deletePhoto(
        _ photo: PhotoRecord,              // The PhotoRecord selected for deletion.
        from modelContext: ModelContext   // Context that manages the SwiftData record.
    ) throws {                             // Errors from saving or deleting the file are passed to the caller.

        // Save the filename before deleting the model object.
        // We still need this filename after the record is removed from the context.
        let fileName = photo.imageFileName

        // Mark the PhotoRecord for deletion in the SwiftData context.
        modelContext.delete(photo)

        // Persist the record deletion.
        // If save() throws, execution stops here and the image file is not deleted.
        try modelContext.save()

        // Now that the SwiftData record has been deleted successfully,
        // remove the corresponding image file from the file system.
        // If file removal fails, the record is already gone and this error is passed to ContentView.
        try PhotoStorage.deleteImage(named: fileName)
    }
    
    // MARK: - Delete Multiple Photos

    // Deletes multiple PhotoRecord objects with one SwiftData save operation,
    // then attempts to delete each corresponding image file.
    static func deletePhotos(
        _ photosToDelete: [PhotoRecord],   // All records selected by the user for deletion.
        from modelContext: ModelContext   // Context that manages those records.
    ) throws {

        // Extract and retain all filenames before deleting the model objects.
        // map(\.imageFileName) is Swift's key-path shorthand for:
        // photosToDelete.map { $0.imageFileName }
        let fileNames = photosToDelete.map(\.imageFileName)

        // Mark every selected PhotoRecord for deletion in the context.
        for photo in photosToDelete {
            modelContext.delete(photo)
        }

        // Save all record deletions together in one operation.
        // If this throws, the code below (which deletes image files) is not reached.
        try modelContext.save()

        // Keep track of image files that could not be deleted.
        var cleanupErrors: [String] = []

        // Attempt to remove every image file, even if an earlier deletion fails.
        for fileName in fileNames {
            do {
                // Delete this image file from the app's PhotoImages directory.
                try PhotoStorage.deleteImage(named: fileName)
            } catch {
                // Record the filename and reason for failure, then continue with the next file.
                cleanupErrors.append("\(fileName): \(error.localizedDescription)")
            }
        }

        // If any image files could not be removed, report all those failures together.
        // The PhotoRecord objects have already been deleted from SwiftData at this point.
        if !cleanupErrors.isEmpty {
            throw PhotoStorageError.imageCleanupFailed(cleanupErrors)
        }
    }
}
