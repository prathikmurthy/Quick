import Foundation

public struct SlotRecordDTO: Equatable {
    public var label: String
    public var pasteValue: String
    public var iconURLString: String
    public var accentColorHex: String

    public init(
        label: String = "",
        pasteValue: String = "",
        iconURLString: String = "",
        accentColorHex: String = ""
    ) {
        self.label = label
        self.pasteValue = pasteValue
        self.iconURLString = iconURLString
        self.accentColorHex = accentColorHex
    }

    public var isEmpty: Bool {
        pasteValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

public struct BuiltSnippet: Equatable {
    public let label: String
    public let fallbackSymbolName: String
    public let pasteValue: String
    public let iconColorHex: String
    public let iconURLString: String?
}

public enum SlotSnippetBuilder {
    public static func snippet(from record: SlotRecordDTO) -> BuiltSnippet? {
        guard !record.isEmpty else { return nil }

        let value = record.pasteValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLabel = record.label.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayLabel: String
        if !trimmedLabel.isEmpty {
            displayLabel = trimmedLabel
        } else if let host = httpHost(in: value) {
            displayLabel = host
        } else {
            displayLabel = value
        }

        let accent = normalizedAccentHex(record.accentColorHex)

        if let host = httpHost(in: value) {
            return BuiltSnippet(
                label: displayLabel,
                fallbackSymbolName: "link",
                pasteValue: value,
                iconColorHex: accent ?? defaultIconColorHex(forHost: host),
                iconURLString: resolveIconURL(record: record, pageHost: host)?.absoluteString
            )
        }

        return BuiltSnippet(
            label: displayLabel,
            fallbackSymbolName: fallbackSymbol(forPlainText: value),
            pasteValue: value,
            iconColorHex: accent ?? "737F94",
            iconURLString: customIconURL(record: record)?.absoluteString
        )
    }

    public static func httpHost(in value: String) -> String? {
        guard let url = URL(string: value), let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https", let host = url.host, !host.isEmpty else {
            return nil
        }
        return host
    }

    static func fallbackSymbol(forPlainText value: String) -> String {
        if value.contains("@"), value.contains(".") {
            return "envelope.fill"
        }
        if value.allSatisfy({ $0.isNumber || $0 == "+" || $0 == "-" || $0 == " " || $0 == "(" || $0 == ")" }) {
            return "phone.fill"
        }
        return "text.quote"
    }

    private static func customIconURL(record: SlotRecordDTO) -> URL? {
        let trimmed = record.iconURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    private static func resolveIconURL(record: SlotRecordDTO, pageHost: String) -> URL? {
        if let custom = customIconURL(record: record) {
            return custom
        }
        return URL(string: "https://www.google.com/s2/favicons?domain=\(pageHost)&sz=128")
    }

    private static func defaultIconColorHex(forHost host: String) -> String {
        let lower = host.lowercased()
        if lower.contains("linkedin") { return "4785F5" }
        if lower.contains("github") { return "333338" }
        return "2EC7C2"
    }

    private static func normalizedAccentHex(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        var hex = trimmed
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6 || hex.count == 8, hex.allSatisfy(\.isHexDigit) else { return nil }
        return hex.uppercased()
    }
}