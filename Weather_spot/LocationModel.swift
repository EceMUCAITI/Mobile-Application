//
//  LocationModel.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 05/11/2026.
//

import Foundation
import SwiftData


@Model

class LocationModel:Identifiable{
    var id = UUID()
    var name: String
    var latitude: Double
    var longitude: Double
    @Attribute(.externalStorage) var imageData: Data?
    var createdAt: Date

    init(name: String, latitude: Double, longitude: Double, imageData: Data? = nil) {
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.imageData = imageData
        self.createdAt = Date()
    }
}
