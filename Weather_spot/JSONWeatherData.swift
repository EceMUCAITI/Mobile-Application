//
//  JSONWeatherData.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 14/12/2026.
//

import Foundation
import UIKit

enum APIKeys {
    static var openWeather: String {
        guard
            let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
            let key = dict["OPENWEATHER_API_KEY"] as? String
        else {
            fatalError("Missing Secrets.plist or OPENWEATHER_API_KEY")
        }
        return key
    }
}

struct CurrentWeather: Decodable{
    let name: String
        let main: Main
        let weather: [Condition]
        let wind: Wind

        struct Main: Decodable {
            let temp: Double
            let feels_like: Double
            let temp_min: Double
            let temp_max: Double
            let humidity: Int
            let pressure: Int
        }

        struct Condition: Decodable {
            let main: String
            let description: String
            let icon: String
        }

        struct Wind: Decodable {
            let speed: Double
        }
}
enum WeatherService {
    static func fetchCurrent(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        var components = URLComponents(string: "https://api.openweathermap.org/data/2.5/weather")!
        components.queryItems = [
            URLQueryItem(name: "lat", value: String(latitude)),
            URLQueryItem(name: "lon", value: String(longitude)),
            URLQueryItem(name: "appid", value: APIKeys.openWeather),
            URLQueryItem(name: "units", value: "metric")
        ]

        let (data, response) = try await URLSession.shared.data(from: components.url!)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(CurrentWeather.self, from: data)
    }
}
