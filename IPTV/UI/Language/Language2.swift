
import SwiftUI
import Foundation

struct LanguageLoading: View {
    var body: some View {
        BaseAppView(
            hideStatusBar: true,
            bgColor: .white,
        ) { inset in
            VStack(spacing: 0) {
                headerView
                    .padding(.horizontal, 16)
            

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(languageList) { item in
                            languageRow(item: item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, max(inset.bottom, 16))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

        }
    }

    private var headerView: some View {
        HStack (spacing: 0){
            AppText("language".localized)
                .textColor(.black)
                .textSize(18)
                .textWeight(.bold)
        

            Spacer()
            AppImage(name: "ic_app_done")
                .tint(.black)
                .frame(24, 24)
                .onTap {
                    navigeteToLang()
                }
        }.fullWidth()
    }

    @ViewBuilder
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
        }
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .contentShape(Rectangle())
    }
    
    func navigeteToLang(){
        
    }
}

#Preview {
    LanguageLoading()
}
