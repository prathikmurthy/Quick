import Foundation
import QuicklyCore
import SwiftUI

struct SlotRecord: Codable, Identifiable, Equatable {
    var id: Int
    var label: String
    var urlString: String
    var iconURLString: String
    /// Optional six-digit RGB hex (no `#`) for wedge highlight and fallback icon tint.
    var accentColorHex: String

    /// Stored as `urlString` on disk for compatibility; holds URL or plain text.
    var pasteValue: String {
        urlString.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedLabel: String {
        label.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedIconURL: String {
        iconURLString.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isEmpty: Bool { pasteValue.isEmpty }

    var trimmedAccentHex: String {
        accentColorHex.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    enum CodingKeys: String, CodingKey {
        case id, label, urlString, iconURLString, accentColorHex
    }

    init(
        id: Int,
        label: String,
        urlString: String,
        iconURLString: String = "",
        accentColorHex: String = ""
    ) {
        self.id = id
        self.label = label
        self.urlString = urlString
        self.iconURLString = iconURLString
        self.accentColorHex = accentColorHex
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        label = try container.decode(String.self, forKey: .label)
        urlString = try container.decode(String.self, forKey: .urlString)
        iconURLString = try container.decodeIfPresent(String.self, forKey: .iconURLString) ?? ""
        accentColorHex = try container.decodeIfPresent(String.self, forKey: .accentColorHex) ?? ""
    }
}

@MainActor
final class SlotConfigurationStore: ObservableObject {
    static let shared = SlotConfigurationStore()

    @Published private(set) var slots: [SlotRecord]

    private let fileURL: URL

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let dir = support.appendingPathComponent("Quickly", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("slots.json")

        if let loaded = Self.load(from: fileURL) {
            slots = loaded
        } else {
            slots = Self.defaultSlots
            Self.save(slots, to: fileURL)
        }
    }

    var radialSlots: [RadialSlot] {
        slots.map { record in
            RadialSlot(
                id: record.id,
                snippet: Self.snippet(from: record),
                title: record.trimmedLabel.isEmpty ? nil : record.trimmedLabel,
                accentColor: Self.accentColor(for: record)
            )
        }
    }

    func pasteValue(forSlot index: Int) -> String? {
        guard slots.indices.contains(index) else { return nil }
        let record = slots[index]
        guard !record.isEmpty else { return nil }
        return record.pasteValue
    }

    var iconURLs: [URL] {
        radialSlots.compactMap(\.snippet?.iconURL)
    }

    func bindingLabel(for index: Int) -> Binding<String> {
        Binding(
            get: { self.slots[index].label },
            set: { newValue in self.updateSlot(index) { $0.label = newValue } }
        )
    }

    func bindingPasteValue(for index: Int) -> Binding<String> {
        Binding(
            get: { self.slots[index].urlString },
            set: { newValue in self.updateSlot(index) { $0.urlString = newValue } }
        )
    }

    func bindingIconURL(for index: Int) -> Binding<String> {
        Binding(
            get: { self.slots[index].iconURLString },
            set: { newValue in self.updateSlot(index) { $0.iconURLString = newValue } }
        )
    }

    func bindingAccentColor(for index: Int) -> Binding<Color> {
        Binding(
            get: {
                if let color = Self.accentColor(for: self.slots[index]) {
                    return color
                }
                return Color(red: 0.93, green: 0.36, blue: 0.44)
            },
            set: { newColor in
                let hex = newColor.quicklyHexRGB() ?? ""
                self.updateSlot(index) { $0.accentColorHex = hex }
            }
        )
    }

    func resetIconToSiteDefault(for index: Int) {
        updateSlot(index) { $0.iconURLString = "" }
    }

    func updateSlotAccent(for index: Int, hex: String) {
        updateSlot(index) { $0.accentColorHex = hex }
    }

    func clearSlot(_ index: Int) {
        updateSlot(index) {
            $0.label = ""
            $0.urlString = ""
            $0.iconURLString = ""
            $0.accentColorHex = ""
        }
    }

    static func accentColor(for record: SlotRecord) -> Color? {
        guard !record.trimmedAccentHex.isEmpty else { return nil }
        return Color(hex: record.trimmedAccentHex)
    }

    private func updateSlot(_ index: Int, mutation: (inout SlotRecord) -> Void) {
        guard slots.indices.contains(index) else { return }
        var updated = slots
        mutation(&updated[index])
        slots = updated
        save()
        Task {
            await SiteIconCache.shared.prefetch(urls: iconURLs)
        }
    }

    func save() {
        Self.save(slots, to: fileURL)
    }

    private static func load(from url: URL) -> [SlotRecord]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode([SlotRecord].self, from: data)
    }

    private static func save(_ slots: [SlotRecord], to url: URL) {
        guard let data = try? JSONEncoder().encode(slots) else { return }
        try? data.write(to: url, options: .atomic)
    }

    private static let defaultSlots: [SlotRecord] = [
        SlotRecord(id: 0, label: "LinkedIn", urlString: "https://www.linkedin.com/in/prathikmurthy/"),
        SlotRecord(id: 1, label: "", urlString: ""),
        SlotRecord(id: 2, label: "", urlString: ""),
        SlotRecord(id: 3, label: "Portfolio", urlString: "https://www.prathikm.dev/"),
        SlotRecord(id: 4, label: "", urlString: ""),
        SlotRecord(id: 5, label: "GitHub", urlString: "https://github.com/prathikmurthy"),
        SlotRecord(id: 6, label: "", urlString: ""),
        SlotRecord(id: 7, label: "", urlString: ""),
    ]

    static func snippet(from record: SlotRecord) -> Snippet? {
        guard !record.isEmpty else { return nil }

        let value = record.pasteValue
        let displayLabel: String
        if !record.trimmedLabel.isEmpty {
            displayLabel = record.trimmedLabel
        } else if let host = httpHost(in: value) {
            displayLabel = host
        } else {
            displayLabel = value
        }

        let tint = accentColor(for: record)
            ?? (httpHost(in: value).map { iconColor(for: $0) }
                ?? Color(red: 0.45, green: 0.5, blue: 0.58))

        if let host = httpHost(in: value) {
            return Snippet(
                label: displayLabel,
                fallbackSymbolName: "link",
                pasteValue: value,
                iconColor: tint,
                iconURL: resolveIconURL(record: record, pageHost: host)
            )
        }

        return Snippet(
            label: displayLabel,
            fallbackSymbolName: fallbackSymbol(forPlainText: value),
            pasteValue: value,
            iconColor: tint,
            iconURL: customIconURL(record: record)
        )
    }

    private static func httpHost(in value: String) -> String? {
        guard let url = URL(string: value), let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https", let host = url.host, !host.isEmpty else {
            return nil
        }
        return host
    }

    private static func customIconURL(record: SlotRecord) -> URL? {
        guard !record.trimmedIconURL.isEmpty else { return nil }
        return URL(string: record.trimmedIconURL)
    }

    private static func resolveIconURL(record: SlotRecord, pageHost: String) -> URL? {
        if let custom = customIconURL(record: record) {
            return custom
        }
        return URL(string: "https://www.google.com/s2/favicons?domain=\(pageHost)&sz=128")
    }

    private static func fallbackSymbol(forPlainText value: String) -> String {
        if value.contains("@"), value.contains(".") {
            return "envelope.fill"
        }
        if value.allSatisfy({ $0.isNumber || $0 == "+" || $0 == "-" || $0 == " " || $0 == "(" || $0 == ")" }) {
            return "phone.fill"
        }
        return "text.quote"
    }

    private static func iconColor(for host: String) -> Color {
        let lower = host.lowercased()
        if lower.contains("linkedin") {
            return Color(red: 0.28, green: 0.52, blue: 0.96)
        }
        if lower.contains("github") {
            return Color(red: 0.2, green: 0.2, blue: 0.22)
        }
        return Color(red: 0.18, green: 0.78, blue: 0.76)
    }
}