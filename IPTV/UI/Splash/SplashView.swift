//
//  SplashView.swift
//  IPTV
//
//  Created by Đông Đông on 28/2/26.
//
import SwiftUI

struct SplashView: View {
    @EnvironmentObject var appRouter: AppRouter
    @State private var navigate = false
    @State private var p: CGFloat = 0
    var body: some View {
        BaseAppView(hideStatusBar: true,bgColor:.white){ insert in
            VStack(alignment: .center, spacing: 0) {
                AppSpacer(h: 20.heightPercent)
                
                AppImage(name:"logo_splash")
                    .cornerRadius(12, corners: UIRectCorner.allCorners)
                AppText("IPTV")
                
                    .textColor(.black)
                    .textSize(40)
                    .textWeight(.bold)
                    .paddingTop(12)
                
                AppSpacer()
                AppText("may_constant_ads".localized)
                    .textColor(.black)
                    .textSize(12)
                    .textWeight(.regular)
                    .paddingTop(12)
                    .paddingBottom(8)
                
                IndeterminateLinearProgressBar(
                    height: 6,
                    gradient: [.cyan, .blue],
                    trackColor: Color.cyan.opacity(0.5),
                    speed: 0.9
                ).paddingH(10.widthPercent)
                AppSpacer(h:18)
                
            }.onAppear{
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        appRouter.reset(to: .langloading)
                    }
                }
            }
        }
    }
}


#Preview {
    SplashView()
}
