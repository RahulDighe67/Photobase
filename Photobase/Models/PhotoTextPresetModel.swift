//
//  PhotoTextPresetModel.swift
//  Photobase
//
//  Created by Rahul on 11/9/26.
//

import SwiftUI

struct PhotoTextPresetModel {

    // MARK: - Properties

    private let storageKey = "photoTextPresetsJSON"

    private let defaultPresets = [
        "None",
        "Vacation Photo",
        "Grocery List",
        "Games"
    ]

    // Presets currently available
    private(set) var presets: [String]

    // MARK: - Initialization

    init() {
        let json = UserDefaults.standard.string(
            forKey: storageKey
        )

        if let json = json,
           let data = json.data(using: .utf8),
           let values = try? JSONDecoder().decode(
               [String].self,
               from: data
           ) {
            presets = values
        } else {
            presets = defaultPresets
        }
    }

    // MARK: - Add Preset

    mutating func addPreset(_ newPreset: String) {

        let value = newPreset.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !value.isEmpty else { return }

        // Prevent duplicates
        let alreadyExists = presets.contains {
            $0.localizedCaseInsensitiveCompare(value)
                == .orderedSame
        }

        guard !alreadyExists else { return }

        presets.append(value)

        savePresets()
    }

    // MARK: - Delete Preset

    mutating func deletePresets(at offsets: IndexSet) {

        presets.remove(atOffsets: offsets)

        savePresets()
    }

    // MARK: - Persistence

    private func savePresets() {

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

    static func decodePresets(from json: String) -> [String] {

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
}
