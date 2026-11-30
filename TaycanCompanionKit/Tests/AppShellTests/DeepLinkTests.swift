import Foundation
import Testing

@testable import AppShell

struct DeepLinkTests {
    @Test(arguments: [
        ("taycancompanion://vehicle", DeepLink.section(.vehicle)),
        ("taycancompanion://settings", DeepLink.section(.settings)),
        ("taycancompanion://charging", DeepLink.section(.charging)),
        ("taycancompanion://trips", DeepLink.section(.trips)),
        ("taycancompanion://map", DeepLink.section(.map)),
        ("taycancompanion://map/reach", DeepLink.reach),
        ("taycancompanion://items/new", DeepLink.section(.vehicle)),
        ("taycancompanion://unknown", DeepLink.section(.vehicle)),
    ])
    func opensTheRightPlace(link: String, expected: DeepLink) throws {
        let url = try #require(URL(string: link))
        #expect(DeepLink.handles(url))
        #expect(DeepLink(url: url) == expected)
    }

    @Test func ignoresOtherSchemes() throws {
        #expect(!DeepLink.handles(try #require(URL(string: "https://example.com"))))
    }
}
