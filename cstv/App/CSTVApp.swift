import SwiftUI
import UIKit
import CoreText

@main
struct CSTVApp: App {
    private let appContainer = AppContainer()

    init() {
        registerAppFonts()
        UIRefreshControl.appearance().tintColor = AppColors.refreshIndicator
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(appContainer: appContainer)
        }
    }

    private func registerAppFonts() {
        registerFont(named: "Roboto-VariableFont_wdth,wght", fileExtension: "ttf")
        registerFont(named: "Roboto-Italic-VariableFont_wdth,wght", fileExtension: "ttf")
    }

    private func registerFont(named name: String, fileExtension: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: fileExtension) else {
            return
        }

        var error: Unmanaged<CFError>?
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
    }
}
