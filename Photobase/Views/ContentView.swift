//
//  ContentView.swift
//
//  Created by Rahul on 10/11/26.
//


// MARK: - Framework Imports

import SwiftUI       // Provides SwiftUI views and UI components.
import SwiftData     // Provides persistent data storage and ModelContext.
import PhotosUI      // Provides PhotosPicker for selecting photos.
import UIKit         // Provides UIKit image types such as UIImage.

// MARK: - ContentView

// Main screen of the Photobase application.
struct ContentView: View {
    // MARK: SwiftData Properties

    // Retrieves the ModelContext from the SwiftData environment.
    // The model context is used to insert, delete, and save PhotoRecord objects.
    // It is made available by .modelContainer(for: PhotoRecord.self)
    @Environment(\.modelContext)
    private var modelContext

    // @Query fetches PhotoRecord objects from SwiftData.
    // Results are automatically updated when the underlying data changes.
    // Photos are sorted by dateAdded, newest first.
    @Query(sort: \PhotoRecord.dateAdded, order: .reverse)
    private var photos: [PhotoRecord]


    // MARK: Preset Storage (Previous Implementation)

    // Persistent storage for presets.
    // @AppStorage stores information in Apple's UserDefaults.
    // The storage key was "photoTextPresetsJSON".
    // The value was a String containing JSON-encoded preset values.

    //@AppStorage("photoTextPresetsJSON")
    //private var presetsJSON =
    //    "[\"None\",\"Vacation Photo\",\"Grocery List\",\"Games\"]"


    // MARK: View State Properties

    // Stores the text entered into the search field.
    // Starts with an empty String, meaning no search filter is applied.
    @State private var searchText = ""

    // Stores the photos selected by PhotosPicker.
    // Each PhotosPickerItem represents a selected photo from the library.
    @State private var selectedItems: [PhotosPickerItem] = []

    // Controls whether the Settings sheet is displayed.
    // true = show SettingsView; false = hide it.
    @State private var showingSettings = false

    // Stores the PhotoRecord currently being edited.
    // nil means no photo is being edited.
    @State private var editingPhoto: PhotoRecord?

    // Previous editing state, no longer needed because
    // EditPhotoTextView manages its own editedText state.
    // @State private var editedText = ""

    // Stores the PhotoRecord currently being viewed full screen.
    // nil means no photo is being displayed full screen.
    @State private var viewingPhoto: PhotoRecord?

    // Previous Boolean state for displaying the full-screen photo.
    // The optional viewingPhoto property now controls the presentation.
    //@State private var showingFullScreenPhoto = false

    // Controls whether the user is selecting photos for deletion.
    // true = selection mode; false = normal browsing mode.
    @State private var selectionMode = false

    // Stores the UUIDs of photos selected for deletion.
    // Set prevents duplicate UUID values.
    @State private var selectedForDeletion: Set<UUID> = []

    // Indicates whether photo importing is currently in progress.
    // Used to display a progress indicator and disable the picker.
    @State private var isImporting = false

    // Stores an optional error message.
    // nil means there is no error to display.
    @State private var importError: String?


    // MARK: Preset Model

    // Creates and owns the observable preset model.
    // @State keeps the model reference associated with this view's identity.
    // PhotoTextPresetModel manages the available preset strings.
    @State private var presetModel = PhotoTextPresetModel()

    // Previous computed property for decoding preset values.
    // Presets are now accessed through presetModel.presets.
    // private var presets: [String] {
    //     PhotoTextPresetModel.decodePresets(from: AppConstants.presetsJSON)
    // }


    // MARK: - Filter Photos

    // Computed property that returns photos matching the search text.
    // This property is recalculated when its dependencies change.
    private var filteredPhotos: [PhotoRecord] {

        // If the search field is empty, return all photos.
        guard !searchText.isEmpty else {
            return photos
        }

        // Filter the photos based on their customText property.
        // $0 represents the current PhotoRecord being examined.
        // localizedCaseInsensitiveContains searches without case sensitivity
        // and supports locale-aware text comparison.
        return photos.filter {
            $0.customText.localizedCaseInsensitiveContains(searchText)
        }
    }


    
    // MARK: - Main View

    // body describes the user interface displayed by ContentView.
    var body: some View {

        // NavigationStack provides navigation and a navigation bar.
        NavigationStack {

            // List displays the photos in a vertically scrolling list.
            List {

                // Display a message if there are no matching photos.
                if filteredPhotos.isEmpty {

                    // ContentUnavailableView displays an empty-state message.
                    ContentUnavailableView(

                        // Choose the title depending on whether search is active.
                        searchText.isEmpty
                            ? "No Photos Yet"
                            : "No Matching Photos",

                        // SF Symbol displayed with the empty-state message.
                        systemImage: "photo.on.rectangle.angled",

                        // Display an appropriate explanation.
                        description: Text(
                            searchText.isEmpty
                                ? "Tap + to add photos from your library."
                                : "Try another search term."
                        )
                    )
                }

                // Iterate through the filtered PhotoRecord objects.
                // Each photo is passed to a separate PhotoRowView.
                ForEach(filteredPhotos) { photo in

                    // Previous implementation used a local photoRow function.
                    // The row is now implemented in a reusable separate view.
                    // photoRow(photo)

                    // Create a PhotoRowView for the current photo.
                    PhotoRowView(

                        // Pass the current PhotoRecord to the child view.
                        photo: photo,

                        // Tell the row whether selection mode is active.
                        selectionMode: selectionMode,

                        // Check whether this photo's UUID is in the selection Set.
                        isSelected: selectedForDeletion.contains(photo.id),

                        // Closure executed when the thumbnail is tapped.
                        // Stores this photo so the full-screen view is presented.
                        onViewFullScreen: {
                            viewingPhoto = photo
                        },

                        // Closure executed when the edit button is tapped.
                        // Stores this photo so the editing sheet is presented.
                        onEditText: {
                            editingPhoto = photo
                        },

                        // Closure executed when the row is tapped in selection mode.
                        // Calls the function that adds or removes its UUID.
                        onToggleSelection: {
                            toggleDeletionSelection(photo)
                        },

                        // Closure executed when the user swipes to delete.
                        // Calls the function that deletes this photo.
                        onDelete: {
                            deletePhoto(photo)
                        }
                    )
                }
            }

            // Set the navigation bar title.
            .navigationTitle("Photobase")

            // Add a searchable text field to the navigation interface.
            .searchable(

                // Two-way binding between the search field and searchText.
                text: $searchText,

                // Placeholder displayed inside the search field.
                prompt: "Search photo text"
            )


            // MARK: Navigation Bar Buttons

            // Add buttons to the navigation bar.
            .toolbar {

                // Place the photo picker button on the leading side.
                ToolbarItem(placement: .topBarLeading) {

                    // PhotosPicker allows the user to select photos
                    // from the device's photo library.
                    PhotosPicker(

                        // Bind the picker selection to selectedItems.
                        selection: $selectedItems,

                        // Allow the user to select up to 20 photos at once.
                        maxSelectionCount: 20,

                        // Only allow image selections.
                        matching: .images
                    ) {

                        // Display a plus icon as the picker button.
                        Image(systemName: "plus")
                    }

                    // Disable the picker while photos are being imported.
                    .disabled(isImporting)
                }


                // Group buttons on the trailing side of the navigation bar.
                ToolbarItemGroup(placement: .topBarTrailing) {

                    // MARK: Settings Button

                    // Button that opens the Settings screen.
                    Button {

                        // Set showingSettings to true.
                        // This triggers the Settings sheet below.
                        showingSettings = true

                    } label: {

                        // Display the gear-shaped Settings icon.
                        Image(systemName: "gearshape")
                    }


                    // MARK: Select / Cancel Button

                    // Change the button title based on the current selection mode.
                    Button(selectionMode ? "Cancel" : "Select") {

                        // Toggle selection mode.
                        // true becomes false and false becomes true.
                        selectionMode.toggle()

                        // Clear all previously selected photo UUIDs.
                        // This prevents old selections from remaining.
                        selectedForDeletion.removeAll()
                    }


                    // MARK: Delete Selected Button

                    // Only show the delete button while selection mode is active.
                    if selectionMode {

                        // Create a destructive delete button.
                        Button(role: .destructive) {

                            // Delete all photos whose UUIDs are selected.
                            deleteSelectedPhotos()

                        } label: {

                            // Display the trash icon.
                            Image(systemName: "trash")
                        }

                        // Disable the button if no photos have been selected.
                        .disabled(selectedForDeletion.isEmpty)
                    }
                }
            }


            // MARK: Import Progress Overlay

            // Places a view on top of the List when importing is in progress.
            .overlay {

                // Only display the progress indicator while importing.
                if isImporting {

                    // Show a progress indicator with a descriptive message.
                    ProgressView("Importing photos...")

                        // Add space around the progress indicator.
                        .padding()

                        // Apply a system material background.
                        .background(.regularMaterial)

                        // Round the corners of the progress indicator background.
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }


            // MARK: Monitor Photo Picker Selection

            // Detect changes to selectedItems.
            // The two parameters are the old and new values.
            .onChange(of: selectedItems) { _, items in

                // Exit if the user has not selected any photos.
                guard !items.isEmpty else { return }

                // Start an asynchronous task to import the selected photos.
                Task {

                    // Call the async import function.
                    await importPhotos(items)
                }
            }


            // MARK: Settings Sheet

            // Present SettingsView when showingSettings becomes true.
            .sheet(isPresented: $showingSettings) {

                // Provide a navigation bar for the Settings screen.
                NavigationStack {

                    // Pass the observable preset model to SettingsView.
                    // Both views use the same model instance.
                    SettingsView(presetModel: presetModel)
                }
            }


            // MARK: Edit Photo Sheet

            // Present EditPhotoTextView when editingPhoto is not nil.
            // The selected PhotoRecord is supplied as the sheet's item.
            .sheet(item: $editingPhoto) { photo in

                // Create the editing screen for the selected photo.
                EditPhotoTextView(

                    // Pass the selected PhotoRecord.
                    photo: photo,

                    // Pass the current preset strings from the preset model.
                    presets: presetModel.presets,

                    // Pass a binding to the parent's error message.
                    // The child view can update importError if saving fails.
                    importError: $importError
                )
            }


            // MARK: Full-Screen Photo Presentation

            // Present FullScreenPhotoView when viewingPhoto is not nil.
            .fullScreenCover(item: $viewingPhoto) { photo in

                // Pass the selected PhotoRecord to the full-screen view.
                FullScreenPhotoView(photo: photo)
            }


            // MARK: Error Alert

            // Display an alert when importError contains a message.
            .alert(
                // Title displayed at the top of the alert.
                "Photobase",

                // Create a custom Binding<Bool> for alert presentation.
                isPresented: Binding(

                    // Return true when an error message exists.
                    get: {
                        importError != nil
                    },

                    // When the alert is dismissed, clear the error message.
                    set: {
                        if !$0 {
                            importError = nil
                        }
                    }
                )
            ) {

                // Add an OK button to dismiss the alert.
                Button("OK", role: .cancel) {

                    // Clear the error message.
                    importError = nil
                }

            } message: {

                // Display the error message.
                // Use an empty String if importError is nil.
                Text(importError ?? "")
            }
        }
    }


    // MARK: - Import Photos

    // @MainActor ensures this function executes on the main actor.
    // This is important because it updates SwiftUI state properties.
    //
    // The function accepts an array of PhotosPickerItem objects.
    // async means the function can perform asynchronous operations.
    @MainActor
    private func importPhotos(_ items: [PhotosPickerItem]) async {

        // Set the importing flag to true.
        // This displays the progress indicator and disables the picker.
        isImporting = true

        // defer guarantees this cleanup code runs when the function exits,
        // including when an error occurs.
        defer {

            // Indicate that importing has finished.
            isImporting = false

            // Clear the picker selection.
            // This allows the user to select photos again later.
            selectedItems = []
        }

        // Ask PhotoLibraryService to import the selected photos.
        // Pass the SwiftData ModelContext so the service can insert records
        // and save them.
        //
        // The service returns an optional error message.
        if let error = await PhotoLibraryController.importPhotos(
            items,
            into: modelContext
        ) {

            // Store the returned error message.
            // This causes the alert above to appear.
            importError = error
        }
    }


    // MARK: - Delete Photos


    // MARK: Toggle Photo Selection

    // Adds or removes a photo's UUID from the deletion selection Set.
    private func toggleDeletionSelection(_ photo: PhotoRecord) {

        // Check whether this photo is already selected.
        if selectedForDeletion.contains(photo.id) {

            // Remove its UUID if it is already selected.
            selectedForDeletion.remove(photo.id)

        } else {

            // Add its UUID if it is not already selected.
            selectedForDeletion.insert(photo.id)
        }
    }


    // MARK: Delete One Photo

    // Deletes one PhotoRecord and its associated image file.
    private func deletePhoto(_ photo: PhotoRecord) {

        // Use do-catch because the deletion operation can throw an error.
        do {

            // Ask PhotoLibraryService to delete the photo.
            // Pass the SwiftData ModelContext.
            // The service handles the SwiftData record and image file.
            try PhotoLibraryController.deletePhoto(
                photo,
                from: modelContext
            )

            // Remove the deleted photo's UUID from the selection Set.
            selectedForDeletion.remove(photo.id)

        } catch {

            // Store an error message if deletion fails.
            // The alert displays this message to the user.
            importError = "Could not delete photo: \(error.localizedDescription)"
        }
    }


    // MARK: Delete Multiple Photos

    // Deletes all photos currently selected by the user.
    private func deleteSelectedPhotos() {

        // Filter the complete photos array.
        // Keep only photos whose UUID exists in selectedForDeletion.
        let selected = photos.filter {
            selectedForDeletion.contains($0.id)
        }

        // Use do-catch because deleting photos can throw an error.
        do {

            // Ask PhotoLibraryService to delete all selected photos.
            // The service receives the selected records and ModelContext.
            try PhotoLibraryController.deletePhotos(
                selected,
                from: modelContext
            )

            // Clear the selection after successful deletion.
            selectedForDeletion.removeAll()

            // Exit selection mode after successful deletion.
            selectionMode = false

        } catch {

            // Display an error if deleting the selected photos fails.
            importError = "Could not delete selected photos: \(error.localizedDescription)"
        }
    }
}
