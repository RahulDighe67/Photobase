//
//  PhotobaseTests.swift
//  PhotobaseTests
//
//  Created by Rahul on 11/27/26.
//


import Testing
import Foundation
@testable import Photobase

@MainActor
struct PhotobaseTests {

    // MARK: - Constants

    struct Constants {
        static let imageFileName = "test-photo.jpg"
        static let customText = "Vacation Photo"
        static let defaultText = "None"
    }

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
}
