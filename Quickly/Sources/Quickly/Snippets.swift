import QuicklyCore
import SwiftUI

struct Snippet: Equatable {
    let label: String
    let fallbackSymbolName: String
    let pasteValue: String
    let iconColor: Color
    let iconURL: URL?
}

struct RadialSlot: Identifiable {
    let id: Int
    let snippet: Snippet?
    /// Shown on the ring when set (even while configuring).
    let title: String?
    /// Per-slot wedge highlight; nil uses the default ring accent.
    let accentColor: Color?

    var isEmpty: Bool { snippet == nil }

    var ringTitle: String? {
        if let title, !title.isEmpty { return title }
        return snippet?.label
    }
}

enum RadialLayout {
    static let slotCount = 8
}