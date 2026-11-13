//
//  FullScreenPhotoView.swift
//  Photobase
//
//  Created by Rahul on 11/12/26.
//


import SwiftUI
import UIKit

struct FullScreenPhotoView: View {
    @Environment(\.dismiss) private var dismiss
    let photo: PhotoRecord

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black
                .ignoresSafeArea()

            if let image = PhotoStorage.loadImage(
                named: photo.imageFileName
            ) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
            } else {
                Text("Unable to load photo")
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.white)
                    .padding()
            }
            .accessibilityLabel("Close photo")
        }
        .preferredColorScheme(.dark)
    }
}

