//
//  AppRoute.swift
//  IPTV
//
//  Created by Đông Đông on 28/2/26.
//

import Combine
import SwiftUI

enum AppRoute: Hashable {
    case splash
    case langloading
    case language
    case onboarding
    case feature
    case home
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var root: AppRoute = .splash
    @Published var path: [AppRoute] = []   // push stack nếu cần

    func reset(to route: AppRoute) {
        path.removeAll()
        root = route
    }

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        _ = path.popLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
