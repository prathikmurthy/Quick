import SwiftUI

struct Snippet: Equatable {
    let label: String
    let fallbackSymbolName: String
    let url: String
    let iconColor: Color
    let iconURL: URL
}

struct RadialSlot: Identifiable {
    let id: Int
    let snippet: Snippet?

    var isEmpty: Bool { snippet == nil }
}

enum RadialLayout {
    static let slotCount = 8
}