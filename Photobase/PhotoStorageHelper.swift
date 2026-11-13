//
//  PhotoStorageHelper.swift
//  Photobase
//
//  Created by Rahul on 11/13/26.
//

import Foundation
import UIKit

enum PhotoStorage {
    private static let directoryName = "PhotoImages"

    /// Returns the directory used to store Photobase images.
    private static func imagesDirectoryURL() throws -> URL {
        let fileManager = FileManager.default

        guard let applicationSupportURL = fileManager.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first else {
            throw PhotoStorageError.applicationSupportDirectoryUnavailable
        }

        let directoryURL = applicationSupportURL
            .appendingPathComponent(directoryName, isDirectory: true)

        try fileManager.createDirectory(
            at: directoryURL,
            withIntermediateDirectories: true
        )

        return directoryURL
    }

    /// Writes image bytes to disk and returns the filename to store in SwiftData.
    static func saveImageData(_ data: Data) throws -> String {
        let fileName = UUID().uuidString + ".img"
        let fileURL = try imagesDirectoryURL()
            .appendingPathComponent(fileName, isDirectory: false)

        try data.write(to: fileURL, options: .atomic)
        return fileName
    }

    /// Loads an image using the filename stored in PhotoRecord.
    static func loadImage(named fileName: String) -> UIImage? {
        do {
            let fileURL = try imagesDirectoryURL()
                .appendingPathComponent(fileName, isDirectory: false)

            return UIImage(contentsOfFile: fileURL.path)
        } catch {
            return nil
        }
    }

    /// Removes an image file. Missing files are treated as already deleted.
    static func deleteImage(named fileName: String) throws {
        let fileURL = try imagesDirectoryURL()
            .appendingPathComponent(fileName, isDirectory: false)

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return
        }

        try FileManager.default.removeItem(at: fileURL)
    }
}

enum PhotoStorageError: LocalizedError {
    case applicationSupportDirectoryUnavailable
    case imageCleanupFailed([String])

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
