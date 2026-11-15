//
//  FullScreenPhotoView.swift
//  Photobase
//
//  Created by Rahul on 11/12/26.
//


import SwiftUI
import UIKit

// Defines a SwiftUI view that displays a selected photo
// using the available screen space.
struct FullScreenPhotoView: View {

    // Gets the dismiss action from the SwiftUI environment.
    // Calling dismiss() closes this full-screen view.
    @Environment(\.dismiss) private var dismiss

    // The PhotoRecord passed from the parent view.
    // It contains the filename used to locate the image on disk.
    let photo: PhotoRecord


    // MARK: - View Layout

    // Describes the user interface for this view.
    var body: some View {

        // ZStack places views on top of one another.
        // .topTrailing aligns the content toward the upper-right corner.
        ZStack(alignment: .topTrailing) {

            // Creates a black background.
            Color.black

                // Extends the black background into areas normally
                // reserved for the status bar and home indicator.
                .ignoresSafeArea()


            // Try to load the image using its filename.
            // PhotoStorage is the helper that reads the image from disk.
            // If loading succeeds, the UIImage is assigned to image.
            if let image = PhotoStorage.loadImage(
                named: photo.imageFileName
            ) {

                // Converts the UIKit UIImage into a SwiftUI Image.
                Image(uiImage: image)

                    // Allows the image to resize to fit its available space.
                    .resizable()

                    // Preserves the image's aspect ratio while fitting it
                    // inside the available space.
                    .scaledToFit()

                    // Allows the image view to use the available width
                    // and height without forcing the image to stretch.
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )

            } else {

                // Display this message if the image could not be loaded.
                Text("Unable to load photo")

                    // Makes the error message white against the black background.
                    .foregroundStyle(.white)

                    // Gives the message the available width and height.
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }


            // Creates a button to close the full-screen photo.
            Button {

                // Calls the dismiss action to close this view.
                dismiss()

            } label: {

                // Displays Apple's filled X-in-a-circle system icon.
                Image(systemName: "xmark.circle.fill")

                    // Sets the icon's font size to 32 points.
                    .font(.system(size: 32))

                    // Makes the icon white.
                    .foregroundStyle(.white)

                    // Adds padding around the button.
                    // This makes the button easier to tap.
                    .padding()
            }

            // Provides an accessibility description for the button.
            // Screen readers can announce "Close photo".
            .accessibilityLabel("Close photo")
        }

        // Forces this view to use dark appearance.
        // This keeps the interface dark while viewing the photo.
        .preferredColorScheme(.dark)
    }
}

