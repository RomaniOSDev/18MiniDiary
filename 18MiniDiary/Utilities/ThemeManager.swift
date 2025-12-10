import SwiftUI
import Combine

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @AppStorage("isDarkMode") var isDarkMode = false
    @AppStorage("isAutoTheme") var isAutoTheme = true
    
    private init() {}
    
    var currentColorScheme: ColorScheme? {
        if isAutoTheme {
            return nil // Use system default
        } else {
            return isDarkMode ? .dark : .light
        }
    }
    
    func toggleDarkMode() {
        isDarkMode.toggle()
        objectWillChange.send()
    }
    
    func setAutoTheme(_ enabled: Bool) {
        isAutoTheme = enabled
        objectWillChange.send()
    }
    
    func setDarkMode(_ enabled: Bool) {
        isDarkMode = enabled
        objectWillChange.send()
    }
}
