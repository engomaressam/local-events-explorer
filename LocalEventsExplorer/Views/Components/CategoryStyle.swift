import SwiftUI

/// One colour per event category, used on cards, map pins and the detail screen.
enum CategoryStyle {

    static func color(for category: String) -> Color {
        switch category {
        case "Concert": .purple
        case "Sports": .green
        case "Theater": .pink
        case "Comedy": .orange
        case "Festival": .teal
        default: .blue
        }
    }
}
