import CoreText
import Foundation
import SwiftUI
import Synchronization

public enum ConceptFont {
    public static let family = "Porsche Next"
    public static let subdirectory = "Fonts"
    private static let registered = Mutex(false)

    public static var isAvailable: Bool { registered.withLock { $0 } }

    @discardableResult
    public static func register(in bundle: Bundle = .main) -> Bool {
        registered.withLock { isRegistered in
            if isRegistered { return true }
            let results = fontURLs(in: bundle).map {
                CTFontManagerRegisterFontsForURL($0 as CFURL, .process, nil)
            }
            isRegistered = results.contains(true)
            return isRegistered
        }
    }

    public static func fontURLs(in bundle: Bundle) -> [URL] {
        ["otf", "ttf"]
            .flatMap {
                bundle.urls(forResourcesWithExtension: $0, subdirectory: subdirectory) ?? []
            }
            .filter { $0.lastPathComponent.hasPrefix("PorscheNext") }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    static func size(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline, .body: 17
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        @unknown default: 17
        }
    }
}

extension Font {
    public static func concept(_ style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        guard ConceptFont.isAvailable else { return .system(style, weight: weight) }
        return .custom(ConceptFont.family, size: ConceptFont.size(style), relativeTo: style)
            .weight(weight)
    }
}
