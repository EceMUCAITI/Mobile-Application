//
//  NotificationManeger.swift
//  Weather_spot
//
//  Created by Ece Mücaiti on 11/12/2026.
//

import Foundation
import UserNotifications

enum NotificationError: Error{
    case permissionDenied
    case unknown
}

enum NotificationManeger {
    static func requestNotificationPermission() async throws{
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        
        switch settings.authorizationStatus{
        case .notDetermined:
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            
            if !granted{
                throw NotificationError.permissionDenied
            }
            
        case .denied:
            throw NotificationError.permissionDenied
            
        case .authorized, .provisional, .ephemeral:
            return
            
        @unknown default:
            throw NotificationError.unknown
        }
    }
    
    static func scheduleNotificationIn(minutes: Double, id:String, title:String, body:String) async throws{
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: minutes*60 , repeats: false )
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        try await UNUserNotificationCenter.current().add(request)  
    }
    
    static func scheduleNotificationAt(hour: Int, minute: Int, id:String, title:String, body:String) async throws{
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let components = DateComponents(hour: hour, minute: minute)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        try await UNUserNotificationCenter.current().add(request)
    }
    
}
