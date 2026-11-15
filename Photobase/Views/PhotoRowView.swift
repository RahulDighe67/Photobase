//
//  PhotoRowView.swift
//  Photobase
//
//  Created by Rahul on 11/12/26.
//


import SwiftUI
// import UIKit
// UIKit is not imported directly because SwiftUI provides access
// to UIImage for this usage in this project.


// A reusable SwiftUI view representing one photo row in the photo list.
struct PhotoRowView: View {

    // The PhotoRecord model containing this photo's metadata,
    // including its image filename, custom text, and date added.
    let photo: PhotoRecord

    // Indicates whether the list is currently in selection mode.
    // For example, selection mode can be enabled to delete multiple photos.
    let selectionMode: Bool

    // Indicates whether this particular photo has been selected.
    let isSelected: Bool


    // MARK: - Closure Properties

    // Closure provided by the parent view.
    // Called when the user taps the photo thumbnail.
    let onViewFullScreen: () -> Void

    // Closure provided by the parent view.
    // Called when the user taps the pencil edit button.
    let onEditText: () -> Void

    // Closure provided by the parent view.
    // Called when the user taps this row while in selection mode.
    let onToggleSelection: () -> Void

    // Closure provided by the parent view.
    // Called when the user performs the swipe-to-delete action.
    let onDelete: () -> Void


    // MARK: - View Layout

    // Describes the user interface for one photo row.
    var body: some View {

        // HStack arranges its child views horizontally.
        // spacing: 12 adds 12 points between the child views.
        HStack(spacing: 12) {

            // MARK: Photo Thumbnail

            // Creates a button around the photo thumbnail.
            // When tapped, it executes the onViewFullScreen closure.
            Button(action: onViewFullScreen) {

                // Group combines the image and placeholder into one view.
                // This lets both alternatives share the same modifiers below.
                Group {

                    // Try to load the image from the file system.
                    // If successful, image contains the loaded UIImage.
                    if let image = PhotoStorage.loadImage(
                        named: photo.imageFileName
                    ) {

                        // Convert the UIKit UIImage into a SwiftUI Image.
                        Image(uiImage: image)

                            // Allow the image to resize.
                            .resizable()

                            // Fill the available thumbnail space.
                            // Some parts of the image may be cropped.
                            .scaledToFill()

                    } else {

                        // Display a gray rounded rectangle if the image
                        // cannot be loaded from the file system.
                        RoundedRectangle(cornerRadius: 8)

                            // Give the placeholder a light gray background.
                            .fill(.gray.opacity(0.2))

                            // Place a photo icon on top of the rectangle.
                            .overlay {

                                // SF Symbol representing a photo.
                                Image(systemName: "photo")

                                    // Use the large title font size.
                                    .font(.largeTitle)

                                    // Use the secondary foreground color.
                                    .foregroundStyle(.secondary)
                            }
                    }
                }

                // Set the thumbnail's width and height to 100 points.
                .frame(width: 100, height: 100)

                // Clip the image or placeholder to rounded corners.
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            // Remove the default button appearance.
            .buttonStyle(.plain)

            // Provide an accessibility description for the thumbnail button.
            .accessibilityLabel("View photo full screen")


            // MARK: Photo Text and Date

            // VStack arranges the text and date vertically.
            // alignment: .leading aligns them to the left.
            // spacing: 8 adds 8 points between the two text views.
            VStack(alignment: .leading, spacing: 8) {

                // Display the custom text stored in PhotoRecord.
                Text(photo.customText)

                    // Display the text using the headline font style.
                    .font(.headline)

                    // Limit the displayed text to three lines.
                    .lineLimit(3)


                // Display the date when this photo was added.
                // style: .date formats the Date as a date.
                Text(photo.dateAdded, style: .date)

                    // Use a smaller caption font.
                    .font(.caption)

                    // Display the date using the secondary color.
                    .foregroundStyle(.secondary)
            }


            // MARK: Edit Button

            // Creates a pencil button to edit the photo's custom text.
            // Executes the onEditText closure when tapped.
            Button(action: onEditText) {

                // Display Apple's pencil system icon.
                Image(systemName: "pencil")

                    // Use the body font size.
                    .font(.body)

                    // Display the pencil in blue.
                    .foregroundStyle(.blue)

                    // Add padding around the pencil button.
                    .padding(8)
            }

            // Use a borderless button style.
            // This is useful when placing buttons inside list rows.
            .buttonStyle(.borderless)

            // Accessibility description for the edit button.
            .accessibilityLabel("Edit photo text")


            // MARK: Spacer

            // Takes up available horizontal space between the edit button
            // and the selection indicator.
            Spacer(minLength: 0)


            // MARK: Selection Indicator

            // Only show the selection indicator when selection mode is enabled.
            if selectionMode {

                // Choose the SF Symbol based on whether this photo is selected.
                Image(
                    systemName: isSelected
                        ? "checkmark.circle.fill"  // Photo is selected.
                        : "circle"                 // Photo is not selected.
                )

                // Set the selection indicator's font size.
                .font(.title2)

                // Display the selection indicator in blue.
                .foregroundStyle(.blue)
            }
        }

        // Make the entire row's rectangular area respond to hit testing,
        // including areas that do not contain visible content.
        .contentShape(Rectangle())

        // Handle taps on the row itself.
        .onTapGesture {

            // Only toggle selection when selection mode is active.
            if selectionMode {

                // Notify the parent view to change this photo's selection.
                onToggleSelection()
            }
        }


        // MARK: Swipe to Delete

        // Adds swipe actions to the row.
        .swipeActions {

            // Creates a destructive Delete button.
            // Calls the onDelete closure when the user taps it.
            Button(role: .destructive, action: onDelete) {

                // Displays the Delete label with a trash icon.
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
