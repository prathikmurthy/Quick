import Foundation

enum AppSupport {
    static let folderName = "Quick"
    private static let legacyFolderName = "Quickly"

    static func directoryURL() -> URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let newDir = support.appendingPathComponent(folderName, isDirectory: true)
        let legacyDir = support.appendingPathComponent(legacyFolderName, isDirectory: true)

        if !FileManager.default.fileExists(atPath: newDir.path),
           FileManager.default.fileExists(atPath: legacyDir.path) {
            try? FileManager.default.moveItem(at: legacyDir, to: newDir)
        }
        try? FileManager.default.createDirectory(at: newDir, withIntermediateDirectories: true)
        return newDir
    }
}