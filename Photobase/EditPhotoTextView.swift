//
//  EditPhotoTextView.swift
//  Photobase
//
//  Created by Rahul Dighe on 11/12/26.
//

import SwiftUI
import SwiftData

struct EditPhotoTextView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let photo: PhotoRecord
    let presets: [String]
    @Binding var importError: String?

    @State private var editedText: String

    init(photo: PhotoRecord, presets: [String], importError: Binding<String?>) {
        self.photo = photo
        self.presets = presets
        self._importError = importError
        self._editedText = State(initialValue: photo.customText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Choose a Preset") {
                    Picker("Photo Text", selection: $editedText) {
                        ForEach(presets, id: \.self) { preset in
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
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        photo.customText = editedText

                        do {
                            try modelContext.save()
                            dismiss()
                        } catch {
                            importError =
                                "Could not save photo text: \(error.localizedDescription)"
                        }
                    }
                }
            }
        }
    }
}

