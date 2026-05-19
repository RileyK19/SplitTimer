//
//  SplitTimerApp.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/18/26.
//

import SwiftUI
import FirebaseCore
import NotificationLog

@main
struct SplitTimerApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .notificationLog(config: NotificationLogConfig(
                    supabaseURL: Config.supabaseAnonKey,
                    supabaseAnonKey: Config.supabaseAnonKey,
                    appID: Config.appID
                ))
        }
    }
}
