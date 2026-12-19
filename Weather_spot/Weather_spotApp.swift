//
//  Weather_spotApp.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 13/10/2026.
//

import SwiftUI
import SwiftData

@main
struct Weather_spotApp: App {
    @StateObject private var locationFetcher = LocationFetcher()

    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationFetcher)
        }
        .modelContainer(for: LocationModel.self)

    }
}
