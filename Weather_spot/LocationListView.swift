//
//  LocationListView.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 05/11/2026.
//

import SwiftUI
import SwiftData

struct LocationListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LocationModel.createdAt, order: .reverse) private var locations: [LocationModel]
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(locations) { loc in
                    NavigationLink{
                        LocationDetailView(thisLocation: loc)
                    } label: {
                        HStack(spacing: 12) {
                            if let data = loc.imageData, let ui = UIImage(data: data) {
                                Image(uiImage: ui)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            VStack(alignment: .leading) {
                                Text(loc.name).font(.headline)
                                Text("\(loc.latitude, specifier: "%.4f"), \(loc.longitude, specifier: "%.4f")")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .onDelete { offsets in
                    for i in offsets { modelContext.delete(locations[i]) }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
                   .toolbar {
                       ToolbarItem(placement: .principal) {
                           HStack(spacing: 6) {
                               Text("Locations").font(.headline)
                               Image(systemName: "heart.fill")
                                   .foregroundStyle(.red)
                                   .keyframeAnimator(initialValue: BounceValues(), repeating: true) { content, v in
                                       content
                                        .scaleEffect(v.scale)
                                        .offset(y: v.yOffset)
                                        .rotationEffect(v.rotation)
                                   } keyframes: { _ in KeyframeTrack(\.scale) {
                                       SpringKeyframe(1.6, duration: 0.25)
                                       CubicKeyframe(0.9, duration: 0.15)
                                       CubicKeyframe(1.0, duration: 0.2)
                                       CubicKeyframe(1.0, duration: 0.4)
                                   }

                                   KeyframeTrack(\.yOffset) {
                                       CubicKeyframe(-28, duration: 0.2)
                                       CubicKeyframe(0, duration: 0.35)
                                       CubicKeyframe(0, duration: 0.45)
                                   }
                                       KeyframeTrack(\.rotation) {
                                       CubicKeyframe(.degrees(-12), duration: 0.15)
                                       CubicKeyframe(.degrees(8), duration: 0.2)
                                       CubicKeyframe(.degrees(0), duration: 0.65)
                                   }
                                   }



                           }
                       }
                       ToolbarItem(placement: .topBarTrailing) {
                           Button { showingAdd = true } label: { Image(systemName: "plus") }
                       }
                   }
                   .sheet(isPresented: $showingAdd) {
                       LocationInput()
                   }
            .overlay {
                if locations.isEmpty {
                    ContentUnavailableView("No locations yet", systemImage: "mappin.slash",
                                           description: Text("Tap + to add one."))
                }
            }
        }
    }
}

#Preview {
    LocationListView()
}
struct BounceValues {
    var scale = 1.0
    var yOffset = 0.0
    var rotation: Angle = .zero
}
