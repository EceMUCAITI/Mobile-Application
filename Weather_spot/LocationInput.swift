//
//  LocationInput.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 27/10/2026.
//

import SwiftUI
import PhotosUI
import SwiftData

struct LocationInput: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var fetcher: LocationFetcher
    
    @State private var Location = ""
    @State private var Longitude = ""
    @State private var Latitude = ""
    @State private var SelectedItem: PhotosPickerItem?
    @State private var SelectedImage: UIImage?
    @State private var ShowingCamera = false
    
    private var parsedLat: Double? {
        guard let v = Double(Latitude.replacingOccurrences(of: ",", with: ".")),
              (-90...90).contains(v) else { return nil }
        return v
    }
    private var parsedLon: Double? {
        guard let v = Double(Longitude.replacingOccurrences(of: ",", with: ".")),
              (-180...180).contains(v) else { return nil }
        return v
    }
    private var canSave: Bool {
        !Location.trimmingCharacters(in: .whitespaces).isEmpty
        && parsedLat != nil && parsedLon != nil
    }
    
    var body: some View {
        VStack{
            TextField("Location name", text: $Location)
                .textFieldStyle(.roundedBorder)
                .padding()
            HStack{
                TextField("Longitude", text: $Longitude)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numbersAndPunctuation)
                    .padding()
                TextField("Latitude", text: $Latitude)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numbersAndPunctuation)
                    .padding()
                Button {
                    if let loc = fetcher.lastLocation {
                        fillCoordinates(from: loc)
                    } else {
                        fetcher.request()
                    }
                       
                } label: {
                    Image(systemName: "location.fill")
                           .padding()
                           .background(Color.blue)
                           .foregroundColor(.white)
                           .clipShape(Circle())
                }
            }
            
            if let SelectedImage {
                Image(uiImage:
                        SelectedImage)
                .resizable()
                .scaledToFit()
                .frame(height:300)
                .cornerRadius(25)
            }
            else{
//#if DEBUG
//                Image("placeHolder")
//                    .resizable()
//                    .scaledToFit()
//                    .frame(height:300)
//                    .cornerRadius(25)
//#endif
            }
            HStack{
                Button(action: {
                    ShowingCamera=true
                }){
                    Text("Take a Photo")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity )
                        .background(Color  .blue)
                        .foregroundColor( .white)
                        .cornerRadius(25)
                }
                .sheet(isPresented: $ShowingCamera){
                    CameraView(image: $SelectedImage)
                }
                PhotosPicker(
                    selection: $SelectedItem,
                    matching: .images,
                    photoLibrary: .shared())
                {
                    Text("Select Photo")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity )
                        .background(Color  .blue)
                        .foregroundColor( .white)
                        .cornerRadius(25)
                }}
            .onChange(of: SelectedItem){_, newItem in
                guard let newItem else{return}
                Task{
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data)
                    {SelectedImage = image}
                }
            }
            
            Button(action: save){
                Text("Save Location")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity )
                    .background(Color  .blue)
                    .foregroundColor( .white)
                    .cornerRadius(25)
            }
            .disabled(!canSave)
            .padding()
        }
    }
    
    private func fillCoordinates(from location: CLLocation) {
        Latitude = String(format: "%.6f", location.coordinate.latitude)
        Longitude = String(format: "%.6f", location.coordinate.longitude)
    }
    
    private func save(){
        guard let lat = parsedLat, let lon = parsedLon else {return}
        
        let newLocation = LocationModel(
            name: Location.trimmingCharacters(in: .whitespaces),
            latitude: lat,
            longitude: lon,
            imageData: SelectedImage?.jpegData(compressionQuality: 0.8)
        )
        modelContext.insert(newLocation)
        dismiss()
    }
}
#Preview {
    LocationInput()
        .environmentObject(LocationFetcher())
}
