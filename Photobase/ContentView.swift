//
//  ContentView.swift
//  Photobase phase 1:
//  add photos and delete in a vstack list
//
//  Created by Rahul on 10/11/26.
//


import SwiftUI
import PhotosUI

struct ContentView: View {

    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var photos: [UIImage] = []

    var body: some View {
        NavigationStack {
            VStack {
                // Select photos from the photo library
                PhotosPicker(
                    selection: $selectedItems,
                    maxSelectionCount: 20,
                    matching: .images
                ) {
                    Text("Select Photos")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.blue)
                        .cornerRadius(10)
                }
                .padding()

                // Display photos vertically
                List {
                    ForEach(photos.indices, id: \.self) { index in
                        VStack(spacing: 10) {

                            Image(uiImage: photos[index])
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 10)
                                )

                            // Delete individual photo
                            Button(role: .destructive) {
                                photos.remove(at: index)
                            } label: {
                                Label(
                                    "Delete Photo",
                                    systemImage: "trash"
                                )
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Photobase images")
            .onChange(of: selectedItems) { _, newItems in
                Task {
                    var loadedPhotos: [UIImage] = []

                    for item in newItems {
                        if let data = try? await item.loadTransferable(
                            type: Data.self
                        ),
                        let image = UIImage(data: data) {
                            loadedPhotos.append(image)
                        }
                    }

                    photos = loadedPhotos
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
