//
//  PhotoTextPresetModel.swift
//  Photobase
//
//  Created by Rahul on 11/9/26.
//

import SwiftUI
import Observation

@Observable
final class PhotoTextPresetModel {

    // MARK: - Properties

    // UserDefaults stores information using keys.
    private let storageKey = "photoTextPresetsJSON"

    // The array contains the default presets used when the application has no previously
    // saved preset data
    /*
    private let defaultPresets = [
        "None",
        "Vacation Photo",
        "Grocery List",
        "Games"
    ]
     */

    // Presets currently available
    // Allow setting the property
    private(set) var presets: [String]

    // MARK: - Initialization

    // This is a init to load the presets property
    init() {
        // Accesses the standard UserDefaults database for the application.
        // For the PhotoTextPreset key
        
        let json = UserDefaults.standard.string(
            forKey: storageKey
        )
        // Optional checking since the key might not exists
        // If all three conditions succeed:
        //    1. JSON string exists.
        //    2. String converts to Data.
        //    3. JSON successfully decodes into [String].
        // We assign the decoded array to presets.
        if let json = json,
           let data = json.data(using: .utf8),
           let values = try? JSONDecoder().decode(
               [String].self,
               from: data
           ) {
            presets = values
        } else {
            // Use the default array if it fails
            presets = AppConstants.presets
        }
    }

    // MARK: - Add Preset
    
    // This function adds a new preset
    // it reads the user's input text, removes spaces and newline characters
    // from the beginning and end.
    func addPreset(_ newPreset: String) {

        let value = newPreset.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        // If the string is empty, the function exits.
        guard !value.isEmpty else { return }

        // Prevent duplicates
        let alreadyExists = presets.contains {
            $0.localizedCaseInsensitiveCompare(value)
                == .orderedSame
        }
        // If it is a dupilicate the function exits
        guard !alreadyExists else { return }

        // Do array appending and call savePresets()
        presets.append(value)
        savePresets()
    }

    // MARK: - Delete Preset

    // It allows users to delete presets from the list.
    func deletePresets(at offsets: IndexSet) {

        presets.remove(atOffsets: offsets)

        savePresets()
    }

    // MARK: - Persistence

    private func savePresets() {
        // It converts a swift array into JSON
        guard let data = try? JSONEncoder().encode(presets),
              let json = String(data: data, encoding: .utf8)
        else {
            return
        }

        UserDefaults.standard.set(
            json,
            forKey: storageKey
        )
    }

    // MARK: - Decode Presets
    // returns a swift array of presets from JSON string
    /*
    static func decodePresets1(from json: String) -> [String] {
        
        guard let data = json.data(using: .utf8),
              let values = try? JSONDecoder().decode(
                  [String].self,
                  from: data
              ) else {
            return [
                "None",
                "Vacation Photo",
                "Grocery List",
                "Games"
            ]
        }

        return values
    }
     */
}
