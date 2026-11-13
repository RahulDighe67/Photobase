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
   // @State private var editedText = ""

    @State private var viewingPhoto: PhotoRecord?
    //@State private var showingFullScreenPhoto = false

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
                    //photoRow(photo)
                    PhotoRowView(
                           photo: photo,
                           selectionMode: selectionMode,
                           isSelected: selectedForDeletion.contains(photo.id),
                           onViewFullScreen: { viewingPhoto = photo },
                           onEditText: { editingPhoto = photo },
                           onToggleSelection: { toggleDeletionSelection(photo) },
                           onDelete: { deletePhoto(photo) }
                       )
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
                EditPhotoTextView(
                    photo: photo,
                    presets: presetModel.presets,
                    importError: $importError
                )
            }
            .fullScreenCover(item: $viewingPhoto) { photo in
                FullScreenPhotoView(photo: photo)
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

    

    // MARK: - Import Photos

    @MainActor
      private func importPhotos(_ items: [PhotosPickerItem]) async {
          isImporting = true
          defer {
              isImporting = false
              selectedItems = []
          }

          if let error = await PhotoLibraryService.importPhotos(items, into: modelContext) {
              importError = error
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
            do {
                try PhotoLibraryService.deletePhoto(photo, from: modelContext)
                selectedForDeletion.remove(photo.id)
            } catch {
                importError = "Could not delete photo: \(error.localizedDescription)"
            }
    }

    private func deleteSelectedPhotos() {
            let selected = photos.filter { selectedForDeletion.contains($0.id) }

            do {
                try PhotoLibraryService.deletePhotos(selected, from: modelContext)
                selectedForDeletion.removeAll()
                selectionMode = false
            } catch {
                importError = "Could not delete selected photos: \(error.localizedDescription)"
            }
    }
}
