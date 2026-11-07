//
//  SettingsView.swift
//  Photobase
//
//  Created by Rahul on 11/7/26.
//


import SwiftUI

struct SettingsView: View {
    @AppStorage("photoTextPresetsJSON")
    private var presetsJSON =
        "[\"None\",\"Vacation Photo\",\"Grocery List\",\"Games\"]"

    @State private var newPreset = ""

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

    private func savePresets(_ values: [String]) {
        guard let data = try? JSONEncoder().encode(values),
              let json = String(data: data, encoding: .utf8) else {
            return
        }

        presetsJSON = json
    }

    private func addPreset() {
        let value = newPreset.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !value.isEmpty else { return }

        let alreadyExists = presets.contains {
            $0.localizedCaseInsensitiveCompare(value) == .orderedSame
        }

        guard !alreadyExists else { return }

        savePresets(presets + [value])
        newPreset = ""
    }

    var body: some View {
        Form {
            Section("Add Preset") {
                HStack {
                    TextField(
                        "Enter preset name",
                        text: $newPreset
                    )
                    .onSubmit {
                        addPreset()
                    }

                    Button(action: addPreset) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(
                        newPreset.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }

            Section("Available Presets") {
                ForEach(presets, id: \.self) { preset in
                    Text(preset)
                }
                .onDelete { offsets in
                    let updated = presets.enumerated()
                        .filter { !offsets.contains($0.offset) }
                        .map(\.element)

                    savePresets(updated)
                }
            }
        }
        .navigationTitle("Settings")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
    }
}
