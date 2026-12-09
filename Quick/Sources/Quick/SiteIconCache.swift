import AppKit
import Foundation

actor SiteIconCache {
    static let shared = SiteIconCache()

    private var memory: [URL: NSImage] = [:]
    private var inFlight: [URL: Task<NSImage?, Never>] = [:]

    func image(for url: URL) -> NSImage? {
        memory[url]
    }

    func prefetch(urls: [URL]) async {
        await withTaskGroup(of: Void.self) { group in
            for url in urls {
                group.addTask { _ = await self.load(url: url) }
            }
        }
    }

    func load(url: URL) async -> NSImage? {
        if let cached = memory[url] {
            return cached
        }
        if let task = inFlight[url] {
            return await task.value
        }

        let task = Task<NSImage?, Never> {
            await fetch(url: url)
        }
        inFlight[url] = task
        let image = await task.value
        inFlight[url] = nil
        if let image {
            memory[url] = image
        }
        return image
    }

    private func fetch(url: URL) async -> NSImage? {
        var request = URLRequest(url: url)
        request.cachePolicy = .returnCacheDataElseLoad
        request.timeoutInterval = 8

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<400).contains(http.statusCode) else {
                return nil
            }
            guard let image = NSImage(data: data), image.isValid else { return nil }
            image.size = NSSize(width: 128, height: 128)
            return image
        } catch {
            return nil
        }
    }
}