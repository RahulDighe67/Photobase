//
//  PhotobaseApp.swift
//  Photobase
//
//  Created by Rahul on 10/11/26.
//

import SwiftUI
import SwiftData

@main
struct PhotobaseApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Initializes SwiftData storage for your PhotoRecord model (photos, custom text, dates, etc.).
        .modelContainer(for: PhotoRecord.self)
    }
}
