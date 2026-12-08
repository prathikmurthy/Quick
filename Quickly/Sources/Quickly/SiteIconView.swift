import SwiftUI

struct SiteIconView: View {
    let snippet: Snippet
    let diameter: CGFloat
    let iconPadding: CGFloat

    @State private var siteImage: NSImage?

    init(snippet: Snippet, diameter: CGFloat, iconPadding: CGFloat = 7) {
        self.snippet = snippet
        self.diameter = diameter
        self.iconPadding = iconPadding
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .overlay {
                    Circle()
                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                }

            if let siteImage {
                Image(nsImage: siteImage)
                    .interpolation(.high)
                    .resizable()
                    .scaledToFit()
                    .padding(iconPadding)
            } else {
                Image(systemName: snippet.fallbackSymbolName)
                    .font(.system(size: diameter * 0.36, weight: .semibold))
                    .foregroundStyle(snippet.iconColor)
            }
        }
        .frame(width: diameter, height: diameter)
        .task(id: snippet.iconURL?.absoluteString ?? snippet.fallbackSymbolName) {
            guard let iconURL = snippet.iconURL else {
                siteImage = nil
                return
            }
            siteImage = await SiteIconCache.shared.load(url: iconURL)
        }
    }
}