//
//  SettingsView.swift
//  Photobase
//
//  Created by Rahul on 11/7/26.
//


import SwiftUI

struct SettingsView: View {
    
    // persistent storage for presets
    // @AppStorage stores information in Apple's UserDefaults
    // storage key is "photoTextPresetsJSON"
    // @AppStorage store a String containing JSON.
    // An array of strings is serialized into a JSON
    @AppStorage("photoTextPresetsJSON")
    
    
    // Intialize default values
    private var presetsJSON =
        "[\"None\",\"Vacation Photo\",\"Grocery List\",\"Games\"]"

    
    // this stores new preset which the user types
    // temporary state owned by the swiftUI
    @State private var newPreset = ""

    // It is a Computed Property which returns a swift array of presets
    private var presets: [String] {
        guard let data = presetsJSON.data(using: .utf8),
              let values = try? JSONDecoder().decode(
                  [String].self,
                  from: data
              ) else {
            return ["None", "Vacation Photo", "Grocery List", "Games"]
        }

        return values
    }

    // It takes a swift array and converts it into JSON
    private func savePresets(_ values: [String]) {
        guard let data = try? JSONEncoder().encode(values),
              let json = String(data: data, encoding: .utf8) else {
            return
        }

        presetsJSON = json
    }

    // This function adds a new preset
    // it reads the user's input text, removes spaces and newline characters
    // from the beginning and end.
    private func addPreset() {
        let value = newPreset.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        // If the string is empty, the function exits.
        guard !value.isEmpty else { return }

        //Check for duplicates
        let alreadyExists = presets.contains {
            $0.localizedCaseInsensitiveCompare(value) == .orderedSame
        }

        // If it is a dupilicate the function exits
        guard !alreadyExists else { return }

        // Do array concatentation and call savePresets()
        savePresets(presets + [value])
        
        // After adding the preset, clear the input field.
        // Because newPreset is @State, SwiftUI updates the text field automatically.
        newPreset = ""
    }

    // User interface for the body of the settings view
    // It orginizes control into sections
    var body: some View {
        Form {
            Section("Add Preset") {
                HStack {
                    TextField(
                        "Enter preset name",
                        text: $newPreset
                    )
                    .onSubmit {
                        // When the user press return on the keyboard
                        // addPreset() executes.
                        addPreset()
                    }

                    // Plus button
                    // This creates a button containing a plus-circle icon.
                    // When clicked, it executes: addPreset()
                    Button(action: addPreset) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    // This disables the plus button when the text field is empty
                    // or contains only whitespace.
                    .disabled(
                        newPreset.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }

            // This displays all your saved presets.
            Section("Available Presets") {
                ForEach(presets, id: \.self) { preset in
                    Text(preset)
                }
                // It allows users to delete presets from the list.
                .onDelete { offsets in
                    let updated = presets.enumerated()
                        .filter { !offsets.contains($0.offset) }
                        .map(\.element)

                    savePresets(updated)
                }
            }
        }
        
        // Sets the navigation bar title to Settings.
        
        .navigationTitle("Settings")
        
        // Adds an Edit button to the top-right corner.
        // When the user taps Edit, SwiftUI enters list editing mode.
        // This allows users to delete rows using the deletion behavior you implemented
        // with .onDelete.
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
    }
}
