
import SwiftUI

struct LanguageLoading: View {
    var body: some View {
        BaseAppView(
            hideStatusBar: true,
            bgColor: .white,
            applySafeAreaPadding: false,
            safeEdges: [.top]
        ) { insert in
            VStack {
                HStack(){
                    AppText("language".localized)
                        .textColor(.black)
                        .textSize(22)
                        .textWeight(.bold)
                        .alignTopLeft()
                    Spacer()
                    AppImage(name:"ic_app_done").color(.black)
                    
                }.fullWidth()
              
                List(languageList){ item in
                    HStack {
                            Image(item.asset)
                                .resizable()
                                .frame(width: 28, height: 28)
                                .clipShape(Circle())
                            Text(item.name)
                            Spacer()
                            Text(item.id).font(.caption).foregroundStyle(.secondary)
                        }
                }
            }
            .fullSize()
            .paddingH(16)
    
        }
    }
}

#Preview {
    LanguageLoading()
}
