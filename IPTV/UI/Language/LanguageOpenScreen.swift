//
//  LanguageOpen.swift
//  IPTV
//
//  Created by Đông Đông on 14/3/26.
//
import SwiftUI
import Foundation
//
//  LanguageOpenScreen.swift
//  IPTV
//

import SwiftUI

// MARK: - ViewController

class LanguageOpenScreen: AppViewController {

    init() {
        super.init(lightStatus: true) { padding, vc in
            LanguageOpenContent(padding: padding, vc: vc)
        }
    }

    override func initialize() {
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
}

// MARK: - Content View

private struct LanguageOpenContent: View {
    let padding: InnerPadding
    weak var vc: UIViewController?

    @State private var selectedId: String = ""

    var body: some View {
        VStack(spacing: 0) {
            headerView
                .padding(.horizontal, 16)
                .padding(.top, padding.top)

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(languageList) { item in
                        languageRow(item: item)
                            .onTapGesture {
                                selectedId = item.id
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, max(padding.bottom, 16))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    // MARK: - Header

    private var headerView: some View {
        HStack(spacing: 0) {
            AppText("language".localized)
                .textColor(.black)
                .textSize(18)
                .textWeight(.bold)

            Spacer()

            AppImage(name: "ic_app_done")
                .tint(.black)
                .frame(width: 24, height: 24)
                .onTapGesture {
                    // Xử lý done, vd:
                    // vc?.finish()
                }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Row

    private func languageRow(item: LanguageItem) -> some View {
        HStack(spacing: 12) {
            Image(item.asset)
                .resizable()
                .scaledToFill()
                .frame(width: 28, height: 28)
                .clipShape(Circle())

            Text(item.name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)

            Spacer()

            Text(item.id)
                .font(.system(size: 12))
                .foregroundColor(.gray)

            if selectedId == item.id {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
                    .font(.system(size: 14, weight: .bold))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .contentShape(Rectangle())
    }
}

#Preview {
    LanguageOpenScreen().asPreview()
}
