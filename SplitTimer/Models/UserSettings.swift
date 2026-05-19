//
//  UserSettings.swift
//  SplitTimer
//
//  Created by Riley Koo on 5/19/26.
//


import Foundation
import Combine

class UserSettings: ObservableObject {
    @Published var userName: String {
        didSet { UserDefaults.standard.set(userName, forKey: "user_name") }
    }

    init() {
        self.userName = UserDefaults.standard.string(forKey: "user_name") ?? ""
    }
}