
import SwiftUI
import Foundation
class Language2Screen: LanguageOpenScreen {
    init(selectedItem: LanguageItem) {
        super.init(screenType: .language2, selectedItem: selectedItem)
    }
}

#Preview {
    Language2Screen(selectedItem: languageList[0]).asPreview()
}
