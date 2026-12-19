//
//  MapView.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 24/10/2026.
//

import SwiftUI
import MapKit
import SwiftData

struct MapView: View {
    @Query private var locations: [LocationModel]
    @EnvironmentObject private var fetcher: LocationFetcher
    @State private var position: MapCameraPosition = .automatic
    


    var body: some View {
        Map(position: $position){
            ForEach (locations){
                loc in
                Marker(
                    loc.name,
                    coordinate: CLLocationCoordinate2D(
                        latitude: loc.latitude,
                        longitude: loc.longitude
                    )
                )
            }
            UserAnnotation()
        }
        .mapStyle(.hybrid)
        .mapControls {
            MapCompass()
                .mapControlVisibility(.visible)
            MapUserLocationButton()
        }
        
        .onAppear{
            fetcher.request()
            }
    }
}

#Preview {
    MapView()
        .environmentObject(LocationFetcher())
}
