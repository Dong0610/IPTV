//
//  SplashViewController.swift
//  IPTV
//
//  Created by Đông Đông on 28/2/26.
//

import SwiftUI

class SplashScreen: AppViewController {

    init() {
        super.init(lightStatus: true) { padding, vc in
            VStack(alignment: .center, spacing: 0) {
                Spacer().frame(height: 20.heightPercent)

                Image("logo_splash")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .cornerRadius(12)

                Text("IPTV")
                    .foregroundColor(.black)
                    .font(.system(size: 40, weight: .bold))
                    .padding(.top, 12)

                Spacer()

                Text("may_constant_ads".localized)
                    .foregroundColor(.black)
                    .font(.system(size: 12, weight: .regular))
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                IndeterminateLinearProgressBar(
                    height: 6,
                    gradient: [.cyan, .blue],
                    trackColor: Color.cyan.opacity(0.5),
                    speed: 0.9
                )
                .padding(.horizontal, 10.widthPercent)
            }
            .padding(.top, padding.top)
            .padding(.bottom, 5.heightPercent)
        }
    }

    override func initialize() {
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.goToLangLoading()
        }
    }

    private func goToLangLoading() {
        pushAndClearAll(Language0())
        finish()
    }
}

#Preview {
    SplashScreen().asPreview()
}

