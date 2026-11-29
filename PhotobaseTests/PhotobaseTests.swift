//
//  PhotobaseTests.swift
//  PhotobaseTests
//
//  Created by Rahul on 11/27/26.
//


import Testing
import Foundation
import SwiftData
import UIKit
@testable import Photobase

@MainActor
@Suite(.serialized)
struct PhotobaseTests {

    // MARK: - Constants

    struct Constants {
        static let imageFileName = "test-photo.jpg"
        static let customText = "Vacation Photo"
        static let defaultText = "None"

        // UserDefaults key used by PhotoTextPresetModel.
        static let presetStorageKey = "photoTextPresetsJSON"

        // A test preset list used to verify loading and persistence.
        static let savedPresets = [
            "None",
            "Travel",
            "Work"
        ]
    }

    // MARK: - Test Helpers

    // Removes previously saved preset data so each test starts with
    // a predictable UserDefaults state.
    private func clearSavedPresets() {
        UserDefaults.standard.removeObject(
            forKey: Constants.presetStorageKey
        )
    }

    // MARK: - PhotoRecord Tests
    
    // MARK: - Test Default Values

    @Test func defaultPhotoRecord() async throws {

        // Given:
        let photo = PhotoRecord(
            imageFileName: Constants.imageFileName
        )

        // Then:
        #expect(photo.customText == Constants.defaultText)
        #expect(photo.imageFileName == Constants.imageFileName)
    }

    // MARK: - Test Custom Text

    @Test func customPhotoText() async throws {

        // Given:
        let photo = PhotoRecord(
            imageFileName: Constants.imageFileName,
            customText: Constants.customText
        )

        // Then:
        #expect(photo.customText == Constants.customText)
    }

    // MARK: - Test UUID Generation

    @Test func uniquePhotoID() async throws {

        // Given:
        let photo1 = PhotoRecord(
            imageFileName: "photo1.jpg"
        )

        let photo2 = PhotoRecord(
            imageFileName: "photo2.jpg"
        )

        // Then:
        #expect(photo1.id != photo2.id)
    }

    // MARK: - Test Date Added

    @Test func photoDateAdded() async throws {

        // Given:
        let beforeCreation = Date()

        // When:
        let photo = PhotoRecord(
            imageFileName: Constants.imageFileName
        )

        let afterCreation = Date()

        // Then:
        #expect(photo.dateAdded >= beforeCreation)
        #expect(photo.dateAdded <= afterCreation)
    }

    // MARK: - Test Custom Text Modification

    @Test func updatePhotoText() async throws {

        // Given:
        let photo = PhotoRecord(
            imageFileName: Constants.imageFileName
        )

        // When:
        photo.customText = Constants.customText

        // Then:
        #expect(photo.customText == Constants.customText)
    }

    // MARK: - PhotoTextPresetModel Tests

    // MARK: Test Default Presets

    @Test func presetModelLoadsDefaultPresets() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        // When:
        let presetModel = PhotoTextPresetModel()

        // Then:
        #expect(presetModel.presets == AppConstants.presets)
    }

    // MARK: Test Loading Saved Presets

    @Test func presetModelLoadsSavedPresets() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let data = try JSONEncoder().encode(Constants.savedPresets)
        let json = String(data: data, encoding: .utf8)!

        UserDefaults.standard.set(
            json,
            forKey: Constants.presetStorageKey
        )

        // When:
        let presetModel = PhotoTextPresetModel()

        // Then:
        #expect(presetModel.presets == Constants.savedPresets)
    }

    // MARK: Test Adding a Preset

    @Test func addPreset() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let newPreset = "Sports"

        // When:
        presetModel.addPreset(newPreset)

        // Then:
        #expect(presetModel.presets.contains(newPreset))
        #expect(presetModel.presets.last == newPreset)
    }

    // MARK: Test Trimming Preset Whitespace

    @Test func addPresetTrimsWhitespace() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let newPreset = "  Family Photos  "

        // When:
        presetModel.addPreset(newPreset)

        // Then:
        #expect(presetModel.presets.contains("Family Photos"))
        #expect(!presetModel.presets.contains(newPreset))
    }

    // MARK: Test Empty Preset

    @Test func addEmptyPresetDoesNotChangePresets() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let originalPresets = presetModel.presets

        // When:
        presetModel.addPreset("   \n  ")

        // Then:
        #expect(presetModel.presets == originalPresets)
    }

    // MARK: Test Duplicate Preset

    @Test func addDuplicatePresetDoesNotChangePresets() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let originalPresets = presetModel.presets

        // When:
        presetModel.addPreset("vacation photo")

        // Then:
        #expect(presetModel.presets == originalPresets)
    }

    // MARK: Test Preset Persistence

    @Test func addPresetSavesToUserDefaults() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let newPreset = "Sports"

        // When:
        presetModel.addPreset(newPreset)

        // Then:
        let savedJSON = UserDefaults.standard.string(
            forKey: Constants.presetStorageKey
        )

        #expect(savedJSON != nil)

        let savedData = savedJSON?.data(using: .utf8)
        let savedPresets = try savedData.map {
            try JSONDecoder().decode([String].self, from: $0)
        }

        #expect(savedPresets == presetModel.presets)
        #expect(savedPresets?.last == newPreset)
    }

    // MARK: Test Deleting a Preset

    @Test func deletePreset() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let presetToDelete = "Vacation Photo"
        let presetIndex = try #require(
            presetModel.presets.firstIndex(of: presetToDelete)
        )

        // When:
        presetModel.deletePresets(at: IndexSet(integer: presetIndex))

        // Then:
        #expect(!presetModel.presets.contains(presetToDelete))
        #expect(presetModel.presets.count == AppConstants.presets.count - 1)
    }

    // MARK: Test Deletion Persistence

    @Test func deletePresetSavesToUserDefaults() async throws {

        // Given:
        clearSavedPresets()
        defer { clearSavedPresets() }

        let presetModel = PhotoTextPresetModel()
        let presetIndex = try #require(
            presetModel.presets.firstIndex(of: "Games")
        )

        // When:
        presetModel.deletePresets(at: IndexSet(integer: presetIndex))

        // Then:
        let savedJSON = try #require(
            UserDefaults.standard.string(
                forKey: Constants.presetStorageKey
            )
        )

        let savedData = try #require(savedJSON.data(using: .utf8))
        let savedPresets = try JSONDecoder().decode(
            [String].self,
            from: savedData
        )

        #expect(savedPresets == presetModel.presets)
        #expect(!savedPresets.contains("Games"))
    }


    // MARK: - PhotoLibraryController Tests

    // Creates an isolated, in-memory SwiftData container for controller tests.
    private func makeInMemoryModelContext() throws -> ModelContext {
        let schema = Schema([PhotoRecord.self])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )
        let container = try ModelContainer(
            for: schema,
            configurations: [configuration]
        )

        return ModelContext(container)
    }

    // Creates a valid image file and a matching PhotoRecord.
    // The record is inserted and saved so deletion tests exercise persisted data.
    private func makeSavedPhotoRecord(
        in modelContext: ModelContext,
        customText: String = Constants.defaultText
    ) throws -> PhotoRecord {
        let image = UIGraphicsImageRenderer(
            size: CGSize(width: 1, height: 1)
        ).image { context in
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        }

        let imageData = try #require(image.pngData())

        let fileName = try PhotoStorage.saveImageData(imageData)
        let photo = PhotoRecord(
            imageFileName: fileName,
            customText: customText
        )

        modelContext.insert(photo)
        try modelContext.save()

        return photo
    }

    // MARK: Test Deleting One Photo

    @Test func deletePhotoRemovesRecordAndImageFile() async throws {

        // Given:
        let modelContext = try makeInMemoryModelContext()
        let photo = try makeSavedPhotoRecord(
            in: modelContext,
            customText: Constants.customText
        )
        let fileName = photo.imageFileName

        #expect(PhotoStorage.loadImage(named: fileName) != nil)

        // When:
        try PhotoLibraryController.deletePhoto(
            photo,
            from: modelContext
        )

        // Then:
        let remainingPhotos = try modelContext.fetch(
            FetchDescriptor<PhotoRecord>()
        )

        #expect(remainingPhotos.isEmpty)
        #expect(PhotoStorage.loadImage(named: fileName) == nil)
    }

    // MARK: Test Deleting Multiple Photos

    @Test func deletePhotosRemovesAllRecordsAndImageFiles() async throws {

        // Given:
        let modelContext = try makeInMemoryModelContext()
        let firstPhoto = try makeSavedPhotoRecord(
            in: modelContext,
            customText: "Vacation Photo"
        )
        let secondPhoto = try makeSavedPhotoRecord(
            in: modelContext,
            customText: "Grocery List"
        )

        let firstFileName = firstPhoto.imageFileName
        let secondFileName = secondPhoto.imageFileName

        // When:
        try PhotoLibraryController.deletePhotos(
            [firstPhoto, secondPhoto],
            from: modelContext
        )

        // Then:
        let remainingPhotos = try modelContext.fetch(
            FetchDescriptor<PhotoRecord>()
        )

        #expect(remainingPhotos.isEmpty)
        #expect(PhotoStorage.loadImage(named: firstFileName) == nil)
        #expect(PhotoStorage.loadImage(named: secondFileName) == nil)
    }

    // MARK: Test Deleting an Empty Photo Collection

    @Test func deletePhotosWithEmptyArrayDoesNotChangeRecords() async throws {

        // Given:
        let modelContext = try makeInMemoryModelContext()
        let photo = try makeSavedPhotoRecord(in: modelContext)
        let originalID = photo.id

        // When:
        try PhotoLibraryController.deletePhotos(
            [],
            from: modelContext
        )

        // Then:
        let remainingPhotos = try modelContext.fetch(
            FetchDescriptor<PhotoRecord>()
        )

        #expect(remainingPhotos.count == 1)
        #expect(remainingPhotos.first?.id == originalID)
        #expect(PhotoStorage.loadImage(named: photo.imageFileName) != nil)
    }

    // MARK: Test Deleting Multiple Photos Leaves Unselected Photos

    @Test func deletePhotosOnlyRemovesSelectedRecords() async throws {

        // Given:
        let modelContext = try makeInMemoryModelContext()
        let selectedPhoto = try makeSavedPhotoRecord(
            in: modelContext,
            customText: "Selected"
        )
        let unselectedPhoto = try makeSavedPhotoRecord(
            in: modelContext,
            customText: "Keep This Photo"
        )
        let selectedFileName = selectedPhoto.imageFileName
        let unselectedFileName = unselectedPhoto.imageFileName
        let unselectedID = unselectedPhoto.id

        // When:
        try PhotoLibraryController.deletePhotos(
            [selectedPhoto],
            from: modelContext
        )

        // Then:
        let remainingPhotos = try modelContext.fetch(
            FetchDescriptor<PhotoRecord>()
        )

        #expect(remainingPhotos.count == 1)
        #expect(remainingPhotos.first?.id == unselectedID)
        #expect(PhotoStorage.loadImage(named: selectedFileName) == nil)
        #expect(PhotoStorage.loadImage(named: unselectedFileName) != nil)

        // Clean up the remaining test image.
        try PhotoLibraryController.deletePhoto(
            unselectedPhoto,
            from: modelContext
        )
    }



    // MARK: - PhotoStorageController Tests

    // Creates a small valid UIImage and returns its PNG representation.
    private func makeTestImageData() throws -> Data {
        let image = UIGraphicsImageRenderer(
            size: CGSize(width: 2, height: 2)
        ).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }

        return try #require(image.pngData())
    }

    // MARK: Test Saving Image Data

    @Test func saveImageDataReturnsFilename() async throws {

        // Given:
        let imageData = try makeTestImageData()

        // When:
        let fileName = try PhotoStorage.saveImageData(imageData)
        defer {
            try? PhotoStorage.deleteImage(named: fileName)
        }

        // Then:
        #expect(!fileName.isEmpty)
        #expect(fileName.hasSuffix(".img"))
        #expect(PhotoStorage.loadImage(named: fileName) != nil)
    }

    // MARK: Test Unique Image Filenames

    @Test func saveImageDataCreatesUniqueFilenames() async throws {

        // Given:
        let imageData = try makeTestImageData()

        // When:
        let firstFileName = try PhotoStorage.saveImageData(imageData)
        let secondFileName = try PhotoStorage.saveImageData(imageData)

        defer {
            try? PhotoStorage.deleteImage(named: firstFileName)
            try? PhotoStorage.deleteImage(named: secondFileName)
        }

        // Then:
        #expect(firstFileName != secondFileName)
    }

    // MARK: Test Loading Saved Image

    @Test func loadImageReturnsSavedImage() throws {

        // Create a 2x2 point image
        let originalImage = UIGraphicsImageRenderer(
            size: CGSize(width: 2, height: 2)
        ).image { context in
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }

        // Convert image into Data
        let imageData = try #require(originalImage.pngData())

        // Save image to file storage
        let fileName = try PhotoStorage.saveImageData(imageData)

        // Delete test image after test completes
        defer {
            try? PhotoStorage.deleteImage(named: fileName)
        }

        // Load image from file storage
        let loadedImage = PhotoStorage.loadImage(named: fileName)

        // Verify image was loaded
        #expect(loadedImage != nil)

        // Compare actual pixel dimensions
        #expect(loadedImage?.cgImage?.width == originalImage.cgImage?.width)
        #expect(loadedImage?.cgImage?.height == originalImage.cgImage?.height)
    }

    // MARK: Test Loading an Unknown Filename

    @Test func loadImageReturnsNilForMissingFile() async throws {

        // Given:
        let missingFileName = UUID().uuidString + ".img"

        // When:
        let loadedImage = PhotoStorage.loadImage(named: missingFileName)

        // Then:
        #expect(loadedImage == nil)
    }

    // MARK: Test Loading Invalid Image Data

    @Test func loadImageReturnsNilForInvalidImageData() async throws {

        // Given:
        let invalidImageData = Data("This is not an image".utf8)
        let fileName = try PhotoStorage.saveImageData(invalidImageData)
        defer {
            try? PhotoStorage.deleteImage(named: fileName)
        }

        // When:
        let loadedImage = PhotoStorage.loadImage(named: fileName)

        // Then:
        #expect(loadedImage == nil)
    }

    // MARK: Test Deleting an Image

    @Test func deleteImageRemovesSavedFile() async throws {

        // Given:
        let imageData = try makeTestImageData()
        let fileName = try PhotoStorage.saveImageData(imageData)

        #expect(PhotoStorage.loadImage(named: fileName) != nil)

        // When:
        try PhotoStorage.deleteImage(named: fileName)

        // Then:
        #expect(PhotoStorage.loadImage(named: fileName) == nil)
    }

    // MARK: Test Deleting a Missing Image

    @Test func deleteImageDoesNotThrowWhenFileIsMissing() async throws {

        // Given:
        let missingFileName = UUID().uuidString + ".img"

        // When / Then:
        // PhotoStorage.deleteImage returns without throwing when
        // the requested image file does not exist.
        try PhotoStorage.deleteImage(named: missingFileName)
    }

}
