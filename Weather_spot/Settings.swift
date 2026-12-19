//
//  Settings.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 06/11/2026.
//

import SwiftUI
import LocalAuthentication

struct Settings: View {
    @State var reminder = true
    @State var notification = true
    @State var celcius = true
    @State private var isAuthenticated = false
    @State private var showError = false
    @State private var errorMessage : String?
    
    var body: some View {
        if(isAuthenticated == false){
            Button(action:authenticateWithBiometrics){
                Label("Unock Settings", systemImage:"lock")
            }
        }else{
            Form{
                Section("Notification"){
                    
                    Button("Request Notification Permission"){
                        Task{
                           try? await NotificationManeger.requestNotificationPermission()
                        }
                    }
                    Button("Schedule Notification In One Minute"){
                        Task{
                            try? await NotificationManeger.scheduleNotificationIn(minutes: 1, id: "test notification", title: "Don't forget to check the weather!", body: "How is the weather in your favoutite places?")
                        }
                    }
                    Button("Schedule Daily Notifications"){
                        Task{
                            try? await NotificationManeger.scheduleNotificationAt(hour: 12, minute: 0, id: "Daily Notifications", title: "Check the weather", body: "Your favourite place is waiting!")
                        }
                    }
                    
                }
                Section("Security"){
                    
                    Button(action:
                            {isAuthenticated = false}){
                        Label("Lock Settings", systemImage:"lock").foregroundStyle(.red)
                    }
                }
                
                Section("App Information"){
                    LabeledContent("App", value:"Weather Spot")
                    LabeledContent("Version", value: "2.0")
                }
            }.alert(isPresented:$showError){
                Alert(title: Text("Authentication Error"), message: Text(errorMessage ?? "unknown error"), dismissButton: .default(Text("Ok ")))
            }
        .navigationTitle("Settings")
        
        }
    }


    func authenticateWithBiometrics(){
        
        let context = LAContext()
        var error:NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error){
            let reason = "Authenticate with Face ID or Touch ID"
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason){
                success, error in  DispatchQueue.main.async{
                    if success{
                        isAuthenticated = true
                    } else{
                        errorMessage = error?.localizedDescription ?? "BiometricFailure"
                        showError = true
                    }
                }
            }
        }else{
            errorMessage = error?.localizedDescription ?? "BiometricFailure"
            showError = true
        }
    }
}

#Preview {
    NavigationStack{
        Settings()
    }
}
