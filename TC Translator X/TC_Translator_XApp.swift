//
//  TC_Translator_XApp.swift
//  TC Translator X
//
//  Created by Tufan Cakir on 04.10.25.
//

import SwiftUI

@main
struct TC_Translator_XApp: App {
    @StateObject private var themeManager = ThemeManager()
    var body: some Scene {
        WindowGroup {
            RootTabView()
                           .environmentObject(themeManager)
        }
    }
}
