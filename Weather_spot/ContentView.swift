//
//  ContentView.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 13/10/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView{
            Tab(Constants.homeString, systemImage: Constants.homeIconString){
                LocationListView()
                
            }
            Tab(Constants.mapString, systemImage: Constants.mapIconString){
                MapView()
            }
            Tab(Constants.settingsString, systemImage: Constants.settingsIconString){
                Settings()
            }
        }
    }
}

#Preview {
    ContentView()
}
