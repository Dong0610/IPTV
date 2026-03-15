
import SwiftUI
import Foundation
class Language0: LanguageOpenScreen {
    private var didNavigate = false
    init(){
        super.init(screenType: .loading, selectedItem:  nil)
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didNavigate else { return }
        didNavigate = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self else { return }
            self.pushAndClearAll(Language1(), animated: false)
        }
    }
}

#Preview {
    Language0().asPreview()
}
