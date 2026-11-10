//
//  SettingsView.swift
//  Photobase
//
//  Created by Rahul on 11/7/26.
//


import SwiftUI

struct SettingsView: View {
    
    /**
     SettingsView doesn't know:
         - How JSON is encoded.
         - How JSON is decoded.
         - How UserDefaults works.
         - How duplicate presets are checked.
         - How presets are saved.
     All of that responsibility belongs to PhotoTextPresetModel.
     */

    // Model owns the preset data
    // The model manages the array of preset strings.
    @State private var presetModel = PhotoTextPresetModel()

    // Temporary user input
    // This property stores what the user types into the TextField.
    @State private var newPreset = ""

    // MARK: - Add Preset

    // addPreset is responsible for taking the user's input and asking the model to add it.
    // We are passing newPreset as an argument.
    // The SettingsView function delegates the actual data management to the model.
    
    /**
     The model:
         1. Removes leading and trailing whitespace.
         2. Checks whether the string is empty.
         3. Checks whether it already exists.
         4. Adds it to the array.
         5. Saves the updated array to UserDefaults.
     */
    
    private func addPreset() {

        // Because newPreset is @State, SwiftUI updates the TextField automatically.
        presetModel.addPreset(newPreset)
        // After adding the preset, we clear the input field.
        newPreset = ""
    }

    // MARK: - View

    var body: some View {
    
        // Creates a form container.
        // A Form organizes controls into sections, typically used for settings screens.
        Form {

            // Creates a section with the heading:
            Section("Add Preset") {

                HStack {

                    TextField(
                        "Enter preset name",
                        text: $newPreset
                    )
                    // Register an action that executes when the user submits the
                    // TextField, typically by pressing Return on the keyboard.
                    .onSubmit {
                        addPreset()
                    }

                    // Execute addPreset function when plus button is clicked
                    Button(action: addPreset) {

                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    
                    // Removes whitespace and newline characters from the beginning and end of
                    // the string.
                    
                    // Checks whether the resulting string is empty.
                    // Disables the button when the condition is true.
                    // This prevents users from adding an empty preset.
                    .disabled(
                        newPreset.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
            
            // Creates another section in the form.
            // Its heading is: Available Presets
            Section("Available Presets") {

                ForEach(
                    presetModel.presets,
                    id: \.self
                ) { preset in

                    Text(preset)
                }
                
                // This attaches a deletion action to the ForEach rows.
                
                // When the user enters Edit mode and deletes rows, SwiftUI provides an
                // IndexSet containing the positions of the rows being deleted.
                .onDelete { offsets in

                    // Remove the selected elements from the array.
                    // Save the updated array to UserDefaults.
                    // Another example of delegating data management to the model
                    presetModel.deletePresets(at: offsets)
                }
            }
        }
        
        // Sets the navigation bar title to Settings.
        // ContentView presents SettingsView inside a NavigationStack.
        .navigationTitle("Settings")
        // Adds toolbar items to the navigation bar.
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {
                // Creates Apple's built-in Edit button.
                // When tapped, it activates list editing mode.
                // This allows the user to delete presets using the .onDelete modifier.

                EditButton()
            }
        }
    }
}
