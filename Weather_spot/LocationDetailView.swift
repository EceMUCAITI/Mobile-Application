//
//  LocationDetailView.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 11/12/2026.
//

import SwiftUI
import CoreLocation

struct LocationDetailView: View {
    
    let thisLocation: LocationModel
    
    @State private var weather: CurrentWeather?
    @State private var errorMessage: String?
    @State private var isLoading = false
    
    private var coordinate: CLLocationCoordinate2D {
          CLLocationCoordinate2D(latitude: thisLocation.latitude,
                                 longitude: thisLocation.longitude)
      }

    var body: some View {
        ScrollView{
            VStack(alignment: .leading, spacing: 20){
                Text(thisLocation.name).font(.largeTitle.bold())
                
                if let data = thisLocation.imageData, let ui = UIImage(data: data) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                weatherSection
                
            }
            .padding()
        }
        .task {
            await loadWeather()
        }
    }
        
        
    @ViewBuilder
    private var weatherSection: some View{
        if isLoading{
            ProgressView("Loading Weather...")
        } else if let weather {
            VStack(alignment: .leading, spacing: 12){
                HStack{
                    if let icon = weather.weather.first?.icon{
                        AsyncImage(url: URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")){
                                image in image.resizable().scaledToFit()
                            }placeholder: {
                                ProgressView()
                            }.frame(width: 70, height: 70)
                        }
                        VStack(alignment: .leading) {
                                               Text("\(Int(weather.main.temp.rounded()))°C")
                                                   .font(.system(size: 44, weight: .bold))
                                               Text(weather.weather.first?.description.capitalized ?? "")
                                                   .foregroundStyle(.secondary)
                                           }
                    }
                    Divider()

                                    Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 8) {
                                        GridRow {
                                            Label("Feels like", systemImage: "thermometer")
                                            Text("\(Int(weather.main.feels_like.rounded()))°C")
                                        }
                                        GridRow {
                                            Label("Min / Max", systemImage: "arrow.up.arrow.down")
                                            Text("\(Int(weather.main.temp_min.rounded()))° / \(Int(weather.main.temp_max.rounded()))°")
                                        }
                                        GridRow {
                                            Label("Humidity", systemImage: "humidity")
                                            Text("\(weather.main.humidity)%")
                                        }
                                        GridRow {
                                            Label("Wind", systemImage: "wind")
                                            Text("\(weather.wind.speed, specifier: "%.1f") m/s")
                                        }
                                        GridRow {
                                            Label("Pressure", systemImage: "gauge")
                                            Text("\(weather.main.pressure) hPa")
                                        }
                                    }
                                }
            .padding()
            .foregroundStyle(.white)
            .background(
                LinearGradient(
                    colors: [Color.secondary, Color.blue],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 16)
            )
                            } else if let errorMessage {
                                Text(errorMessage).foregroundStyle(.red)
                            }
                        }

private func loadWeather() async {
    isLoading = true
    defer { isLoading = false }
    do {
        weather = try await WeatherService.fetchCurrent(
        latitude: thisLocation.latitude,
        longitude: thisLocation.longitude
                )
                } catch {
                errorMessage = "Couldn't load weather: \(error.localizedDescription)"
                }
            }
        }
                    
                    
                
            
        
    


#Preview {
    NavigationStack{
        LocationDetailView(
            thisLocation: LocationModel(name: "Skopje", latitude: 41.9981, longitude: 21.4254)
        )

    }
}
