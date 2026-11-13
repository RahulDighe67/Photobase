//
//  PhotoRowView.swift
//  Photobase
//
//  Created by Rahul on 11/12/26.
//


import SwiftUI
//import UIKit

struct PhotoRowView: View {
    let photo: PhotoRecord
    let selectionMode: Bool
    let isSelected: Bool

    let onViewFullScreen: () -> Void
    let onEditText: () -> Void
    let onToggleSelection: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Tap the thumbnail to open the full-screen viewer.
            Button(action: onViewFullScreen) {
                Group {
                    if let image = PhotoStorage.loadImage(
                        named: photo.imageFileName
                    ) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.gray.opacity(0.2))
                            .overlay {
                                Image(systemName: "photo")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                            }
                    }
                }
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("View photo full screen")

            // Custom text and pencil edit button.
            VStack(alignment: .leading, spacing: 8) {
                Text(photo.customText)
                    .font(.headline)
                    .lineLimit(3)

                Text(photo.dateAdded, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Button(action: onEditText) {
                Image(systemName: "pencil")
                    .font(.body)
                    .foregroundStyle(.blue)
                    .padding(8)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Edit photo text")

            Spacer(minLength: 0)

            if selectionMode {
                Image(
                    systemName: isSelected
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.title2)
                .foregroundStyle(.blue)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if selectionMode {
                onToggleSelection()
            }
        }
        .swipeActions {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
