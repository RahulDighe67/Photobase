//
//  ContentView.swift
//  Photobase phase 1:
//  add photos and delete in a vstack list
//
//  Created by Rahul on 10/11/26.
//


import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct ContentView: View {
    @Environment(\.modelContext)
    private var modelContext

    @Query(sort: \PhotoRecord.dateAdded, order: .reverse)
    private var photos: [PhotoRecord]

    // persistent storage for presets
    // @AppStorage stores information in Apple's UserDefaults
    // storage key is "photoTextPresetsJSON"
    // @AppStorage store a String containing JSON.
    // An array of strings is serialized into a JSON
    //@AppStorage("photoTextPresetsJSON")
    
    // Intialize default values
    //private var presetsJSON =
    //    "[\"None\",\"Vacation Photo\",\"Grocery List\",\"Games\"]"

    @State private var searchText = ""
    @State private var selectedItems: [PhotosPickerItem] = []

    @State private var showingSettings = false
    @State private var editingPhoto: PhotoRecord?
    @State private var editedText = ""

    @State private var viewingPhoto: PhotoRecord?
    @State private var showingFullScreenPhoto = false

    @State private var selectionMode = false
    @State private var selectedForDeletion: Set<UUID> = []

    @State private var isImporting = false
    @State private var importError: String?
    
    
    @State private var presetModel = PhotoTextPresetModel()

   // private var presets: [String] {
   //     PhotoTextPresetModel.decodePresets(from: AppConstants.presetsJSON)
   // }
    
    private var filteredPhotos: [PhotoRecord] {
        guard !searchText.isEmpty else {
            return photos
        }

        return photos.filter {
            $0.customText.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if filteredPhotos.isEmpty {
                    ContentUnavailableView(
                        searchText.isEmpty
                            ? "No Photos Yet"
                            : "No Matching Photos",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text(
                            searchText.isEmpty
                                ? "Tap + to add photos from your library."
                                : "Try another search term."
                        )
                    )
                }

                ForEach(filteredPhotos) { photo in
                    photoRow(photo)
                }
            }
            .navigationTitle("Photobase")
            .searchable(
                text: $searchText,
                prompt: "Search photo text"
            )
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    PhotosPicker(
                        selection: $selectedItems,
                        maxSelectionCount: 20,
                        matching: .images
                    ) {
                        Image(systemName: "plus")
                    }
                    .disabled(isImporting)
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }

                    Button(selectionMode ? "Cancel" : "Select") {
                        selectionMode.toggle()
                        selectedForDeletion.removeAll()
                    }

                    if selectionMode {
                        Button(role: .destructive) {
                            deleteSelectedPhotos()
                        } label: {
                            Image(systemName: "trash")
                        }
                        .disabled(selectedForDeletion.isEmpty)
                    }
                }
            }
            .overlay {
                if isImporting {
                    ProgressView("Importing photos...")
                        .padding()
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .onChange(of: selectedItems) { _, items in
                guard !items.isEmpty else { return }

                Task {
                    await importPhotos(items)
                }
            }
            .sheet(isPresented: $showingSettings) {
                NavigationStack {
                    // Pass singleton model referemce to the sheet
                    SettingsView(presetModel: presetModel)
                }
            }
            .sheet(item: $editingPhoto) { photo in
                NavigationStack {
                    Form {
                        Section("Choose a Preset") {
                            Picker(
                                "Photo Text",
                                selection: $editedText
                            ) {
                                ForEach(presetModel.presets, id: \.self) { preset in
                                    Text(preset).tag(preset)
                                }
                            }

                            TextField(
                                "Or enter custom text",
                                text: $editedText,
                                axis: .vertical
                            )
                        }
                    }
                    .navigationTitle("Edit Photo Text")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                editingPhoto = nil
                            }
                        }

                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                photo.customText = editedText

                                do {
                                    try modelContext.save()
                                    editingPhoto = nil
                                } catch {
                                    importError =
                                        "Could not save photo text: \(error.localizedDescription)"
                                }
                            }
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $showingFullScreenPhoto) {
                if let photo = viewingPhoto,
                   let image = UIImage(data: photo.imageData) {
                    ZStack(alignment: .topTrailing) {
                        Color.black
                            .ignoresSafeArea()

                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity
                            )

                        Button {
                            showingFullScreenPhoto = false
                            viewingPhoto = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(.white)
                                .padding()
                        }
                        .accessibilityLabel("Close photo")
                    }
                    .preferredColorScheme(.dark)
                } else {
                    ZStack {
                        Color.black.ignoresSafeArea()

                        Button("Close") {
                            showingFullScreenPhoto = false
                            viewingPhoto = nil
                        }
                        .foregroundStyle(.white)
                    }
                }
            }
            .alert(
                "Photobase",
                isPresented: Binding(
                    get: { importError != nil },
                    set: { if !$0 { importError = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    importError = nil
                }
            } message: {
                Text(importError ?? "")
            }
        }
    }

    // MARK: - Photo Row

    private func photoRow(_ photo: PhotoRecord) -> some View {
        HStack(spacing: 12) {
            // Tap the thumbnail to open the full-screen viewer.
            Button {
                viewingPhoto = photo
                showingFullScreenPhoto = true
            } label: {
                Group {
                    if let image = UIImage(data: photo.imageData) {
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

            Button {
                editedText = photo.customText
                editingPhoto = photo
            } label: {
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
                    systemName: selectedForDeletion.contains(photo.id)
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
                toggleDeletionSelection(photo)
            }
        }
        .swipeActions {
            Button(role: .destructive) {
                deletePhoto(photo)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: - Import Photos

    @MainActor
    private func importPhotos(_ items: [PhotosPickerItem]) async {
        isImporting = true

        defer {
            isImporting = false
            selectedItems = []
        }

        for item in items {
            do {
                guard let data = try await item.loadTransferable(
                    type: Data.self
                ) else {
                    importError = "The selected photo could not be loaded."
                    continue
                }

                guard UIImage(data: data) != nil else {
                    importError = "The selected file is not a valid image."
                    continue
                }

                let record = PhotoRecord(
                    imageData: data,
                    customText: "None"
                )

                modelContext.insert(record)
                try modelContext.save()

            } catch {
                importError =
                    "Photo import failed: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - Delete Photos

    private func toggleDeletionSelection(_ photo: PhotoRecord) {
        if selectedForDeletion.contains(photo.id) {
            selectedForDeletion.remove(photo.id)
        } else {
            selectedForDeletion.insert(photo.id)
        }
    }

    private func deletePhoto(_ photo: PhotoRecord) {
        modelContext.delete(photo)

        do {
            try modelContext.save()
            selectedForDeletion.remove(photo.id)
        } catch {
            importError =
                "Could not delete photo: \(error.localizedDescription)"
        }
    }

    private func deleteSelectedPhotos() {
        let selected = photos.filter {
            selectedForDeletion.contains($0.id)
        }

        for photo in selected {
            modelContext.delete(photo)
        }

        do {
            try modelContext.save()
            selectedForDeletion.removeAll()
            selectionMode = false
        } catch {
            importError =
                "Could not delete selected photos: \(error.localizedDescription)"
        }
    }
}
