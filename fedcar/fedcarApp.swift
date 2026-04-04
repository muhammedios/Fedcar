//
//  fedcarApp.swift
//  fedcar
//
//  Created by Muhammed Yılmaz on 28.01.2026.
//

import SwiftUI
import UserNotifications
import UIKit

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self

        let hasAsked = UserDefaults.standard.bool(forKey: "notificationPermissionAsked")
        if !hasAsked {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                UserDefaults.standard.set(true, forKey: "notificationPermissionAsked")
                if granted {
                    DispatchQueue.main.async {
                        application.registerForRemoteNotifications()
                    }
                }
            }
        } else {
            application.registerForRemoteNotifications()
        }

        application.shortcutItems = [
            UIApplicationShortcutItem(
                type: "tr.fedcar.search",
                localizedTitle: "Araç Ara",
                localizedSubtitle: nil,
                icon: UIApplicationShortcutIcon(systemImageName: "magnifyingglass")
            ),
            UIApplicationShortcutItem(
                type: "tr.fedcar.favorites",
                localizedTitle: "Favorilerim",
                localizedSubtitle: nil,
                icon: UIApplicationShortcutIcon(systemImageName: "heart.fill")
            )
        ]

        return true
    }

    func application(_ application: UIApplication,
                     performActionFor shortcutItem: UIApplicationShortcutItem,
                     completionHandler: @escaping (Bool) -> Void) {
        if shortcutItem.type == "tr.fedcar.favorites" {
            NotificationCenter.default.post(name: .openFavorites, object: nil)
        } else if shortcutItem.type == "tr.fedcar.search" {
            NotificationCenter.default.post(name: .openSearch, object: nil)
        }
        completionHandler(true)
    }

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        UserDefaults.standard.set(token, forKey: "apnsDeviceToken")
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Push kayıt hatası: \(error.localizedDescription)")
    }

    // Uygulama açıkken gelen bildirim
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }

    // Bildirime tıklanınca
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}

extension Notification.Name {
    static let openFavorites = Notification.Name("openFavorites")
    static let openSearch = Notification.Name("openSearch")
}

@main
struct fedcarApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var favoritesStore = FavoritesStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(favoritesStore)
        }
    }
}
