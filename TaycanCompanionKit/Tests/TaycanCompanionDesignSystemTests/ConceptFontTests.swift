import Foundation
import SwiftUI
import TaycanCompanionDesignSystem
import Testing

struct ConceptFontTests {
    @Test func fallsBackToTheSystemFontWithoutPorscheNext() {
        #expect(!ConceptFont.register(in: .main))
        #expect(!ConceptFont.isAvailable)
        #expect(Font.concept(.title, weight: .semibold) == .system(.title, weight: .semibold))
    }

    @Test func onlyPorscheNextFilesInTheFontsFolderAreCandidates() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ConceptFontTests-\(UUID().uuidString)")
        let fonts = root.appendingPathComponent(ConceptFont.subdirectory)
        try FileManager.default.createDirectory(at: fonts, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        for name in ["PorscheNext-Regular.otf", "PorscheNext-Bold.ttf", "Other.otf", "notes.txt"] {
            FileManager.default.createFile(
                atPath: fonts.appendingPathComponent(name).path, contents: nil)
        }
        let bundle = try #require(Bundle(url: root))
        let names = ConceptFont.fontURLs(in: bundle).map(\.lastPathComponent)
        #expect(names == ["PorscheNext-Bold.ttf", "PorscheNext-Regular.otf"])
    }
}
