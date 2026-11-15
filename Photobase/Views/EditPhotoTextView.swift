//
//  EditPhotoTextView.swift
//  Photobase
//
//  Created by Rahul Dighe on 11/12/26.
//



import SwiftUI
import SwiftData

struct EditPhotoTextView: View {

    // Gets the SwiftData ModelContext from the environment.
    // We use this context to save changes to the PhotoRecord.
    @Environment(\.modelContext) private var modelContext

    // Gets the environment's dismiss action.
    // Calling dismiss() closes this editing screen.
    @Environment(\.dismiss) private var dismiss


    // The photo record that this view will edit.
    // This is passed into EditPhotoTextView by its parent view.
    let photo: PhotoRecord

    // List of preset text options, such as:
    // "None", "Vacation Photo", "Grocery List", and "Games".
    // This is also passed in by the parent view.
    let presets: [String]

    // A binding to an optional error message.
    // The parent view owns this value, and this view can update it.
    @Binding var importError: String?


    // Local state containing the text currently being edited.
    // @State allows this view to update the value as the user types
    // or selects a preset.
    @State private var editedText: String


    // MARK: - Initializer

    // Custom initializer called when the parent creates this view.
    init(photo: PhotoRecord, presets: [String], importError: Binding<String?>) {

        // Store the PhotoRecord passed by the parent.
        self.photo = photo

        // Store the preset options passed by the parent.
        self.presets = presets

        // Connect this view's @Binding property to the parent's binding.
        // The underscore accesses the property wrapper itself.
        self._importError = importError

        // Initialize the @State value with the photo's existing custom text.
        // This displays the current text when the editing screen opens.
        self._editedText = State(initialValue: photo.customText)
    }


    // MARK: - View Layout

    // body describes the user interface displayed by this view.
    var body: some View {

        // Provides a navigation container for this screen.
        NavigationStack {

            // Form groups related input controls into sections.
            Form {

                // Creates a section with the heading "Choose a Preset".
                Section("Choose a Preset") {

                    // Displays a picker that lets the user select a preset.
                    // $editedText passes a binding to the @State property.
                    // When the selection changes, editedText is updated.
                    Picker("Photo Text", selection: $editedText) {

                        // Creates one picker option for every preset.
                        // id: \.self uses each String as its unique identifier.
                        ForEach(presets, id: \.self) { preset in

                            // Displays the preset's text.
                            // tag(preset) associates this option with its value.
                            Text(preset).tag(preset)
                        }
                    }


                    // Allows the user to enter their own custom text.
                    // The same editedText state is shared with the Picker.
                    TextField(
                        "Or enter custom text",  // Placeholder shown when empty.
                        text: $editedText,       // Two-way binding to the state.
                        axis: .vertical           // Allows multiple lines of text.
                    )
                }
            }

            // Sets the title displayed in the navigation bar.
            .navigationTitle("Edit Photo Text")

            // Adds buttons to the navigation bar.
            .toolbar {

                // Adds the Cancel button on the cancellation side.
                ToolbarItem(placement: .cancellationAction) {

                    Button("Cancel") {

                        // Closes the editing screen.
                        // No changes are explicitly saved here.
                        dismiss()
                    }
                }


                // Adds the Save button on the confirmation side.
                ToolbarItem(placement: .confirmationAction) {

                    Button("Save") {

                        // Update the PhotoRecord's customText property
                        // with the text currently held in editedText.
                        photo.customText = editedText

                        // Attempt to persist the updated PhotoRecord.
                        do {

                            // Ask SwiftData's ModelContext to save pending changes.
                            try modelContext.save()

                            // Close the editing screen after a successful save.
                            dismiss()

                        } catch {

                            // If saving fails, update the parent's error message.
                            // The parent can display this message to the user.
                            importError =
                                "Could not save photo text: \(error.localizedDescription)"
                        }
                    }
                }
            }
        }
    }
}
