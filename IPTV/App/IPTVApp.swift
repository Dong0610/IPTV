//
//  IPTVApp.swift
//  IPTV
//
//  Created by Đông Đông on 28/2/26.
//

import SwiftUI

@main
struct IPTVApp: App {
    @StateObject private var router: AppRouter = AppRouter()
    @Storage(key: "langugae_code", defaultValue: "en")
    var language_code: String
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(router)
        }.environment(\.locale, Locale(identifier: language_code))
        
    }
}
