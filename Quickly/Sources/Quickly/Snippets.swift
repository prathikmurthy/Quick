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

    static let slots: [RadialSlot] = [
        RadialSlot(
            id: 0,
            snippet: Snippet(
                label: "LinkedIn",
                fallbackSymbolName: "link",
                url: "https://www.linkedin.com/in/prathikmurthy/",
                iconColor: Color(red: 0.28, green: 0.52, blue: 0.96),
                iconURL: URL(string: "https://www.google.com/s2/favicons?domain=linkedin.com&sz=128")!
            )
        ),
        RadialSlot(id: 1, snippet: nil),
        RadialSlot(id: 2, snippet: nil),
        RadialSlot(
            id: 3,
            snippet: Snippet(
                label: "Portfolio",
                fallbackSymbolName: "globe.americas.fill",
                url: "https://www.prathikm.dev/",
                iconColor: Color(red: 0.18, green: 0.78, blue: 0.76),
                iconURL: URL(string: "https://www.google.com/s2/favicons?domain=prathikm.dev&sz=128")!
            )
        ),
        RadialSlot(id: 4, snippet: nil),
        RadialSlot(
            id: 5,
            snippet: Snippet(
                label: "GitHub",
                fallbackSymbolName: "chevron.left.forwardslash.chevron.right",
                url: "https://github.com/prathikmurthy",
                iconColor: Color(red: 0.2, green: 0.2, blue: 0.22),
                iconURL: URL(string: "https://www.google.com/s2/favicons?domain=github.com&sz=128")!
            )
        ),
        RadialSlot(id: 6, snippet: nil),
        RadialSlot(id: 7, snippet: nil),
    ]

    static func url(forSlot slot: Int) -> String? {
        guard slot >= 0, slot < slots.count else { return nil }
        return slots[slot].snippet?.url
    }

    static var iconURLs: [URL] {
        slots.compactMap(\.snippet?.iconURL)
    }
}