//
//  AppRootView.swift
//  IPTV
//
//  Created by Đông Đông on 28/2/26.
//
import SwiftUI


struct AppRootView: View {

    @EnvironmentObject private var router: AppRouter

    var body: some View {
        NavigationStack(path: $router.path) {
            rootScreen(router.root)
                .navigationDestination(for: AppRoute.self) { route in
                    rootScreen(route)
                }
        }
    }

    @ViewBuilder
    private func rootScreen(_ route: AppRoute) -> some View {
        switch route {
        case .splash:
            SplashView()
        case .langloading:
            LanguageLoading()
        default :
            EmptyView()

        }
    }
}
