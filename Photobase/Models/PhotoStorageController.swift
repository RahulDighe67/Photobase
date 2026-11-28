//
//  PhotoStorageController.swift
//  Photobase
//
//  Created by Rahul on 11/13/26.
//


import Foundation
import UIKit

// MARK: - Photo Storage

enum PhotoStorage {

    // MARK: Properties

    // Folder name where Photobase stores image files.
    private static let directoryName = "PhotoImages"


    // MARK: Directory Management

    /// Returns the directory used to store Photobase images.
    private static func imagesDirectoryURL() throws -> URL {

        let fileManager = FileManager.default

        // Locate the app's Application Support directory.
        guard let applicationSupportURL = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw PhotoStorageError.applicationSupportDirectoryUnavailable
        }

        // Append the PhotoImages folder name to the directory URL.
        let directoryURL = applicationSupportURL
            .appendingPathComponent(directoryName, isDirectory: true)

        // Create the directory if it doesn't already exist.
        try fileManager.createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )

        return directoryURL
    }


    // MARK: Save Image

    /// Saves image data to a file and returns its filename.
    static func saveImageData(_ data: Data) throws -> String {

        // Generate a unique filename using UUID.
        let fileName = UUID().uuidString + ".img"

        // Build the complete URL for the image file.
        let fileURL = try imagesDirectoryURL()
            .appendingPathComponent(fileName, isDirectory: false)

        // Write image bytes to the file system.
        try data.write(to: fileURL, options: .atomic)

        // Return filename to be stored in PhotoRecord.
        return fileName
    }


    // MARK: Load Image

    /// Loads an image using the filename stored in PhotoRecord.
    static func loadImage(named fileName: String) -> UIImage? {

        do {
            // Reconstruct the complete file URL.
            let fileURL = try imagesDirectoryURL()
                .appendingPathComponent(fileName, isDirectory: false)

            // Convert the file contents into a UIImage.
            return UIImage(contentsOfFile: fileURL.path)

        } catch {
            // Return nil if an error occurs.
            return nil
        }
    }


    // MARK: Delete Image

    /// Deletes an image file using its filename.
    static func deleteImage(named fileName: String) throws {

        // Build the complete URL of the image file.
        let fileURL = try imagesDirectoryURL()
            .appendingPathComponent(fileName, isDirectory: false)

        // If the file doesn't exist, there is nothing to delete.
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return
        }

        // Remove the image file.
        try FileManager.default.removeItem(at: fileURL)
    }
}


// MARK: - Photo Storage Errors

enum PhotoStorageError: LocalizedError {

    // MARK: Error Cases

    case applicationSupportDirectoryUnavailable
    case imageCleanupFailed([String])


    // MARK: Error Description

    var errorDescription: String? {

        switch self {

        case .applicationSupportDirectoryUnavailable:
            return "The app's Application Support directory is unavailable."

        case .imageCleanupFailed(let errors):
            return "The photo records were deleted, but some image files could not be removed: "
                + errors.joined(separator: "; ")
        }
    }
}
