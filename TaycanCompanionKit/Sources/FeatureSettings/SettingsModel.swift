import FeatureCore
import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
public final class SettingsModel {
    public var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }
    public var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: Key.language)
            if language == .system {
                defaults.removeObject(forKey: Key.systemLanguages)
            } else {
                defaults.set([language.rawValue], forKey: Key.systemLanguages)
            }
            languageSetting.language = language
        }
    }
    public var network: DemoNetwork = .normal {
        didSet { onNetworkChange(network) }
    }
    @ObservationIgnored public var onNetworkChange: (DemoNetwork) -> Void = { _ in }
    public private(set) var speed: DemoSpeed = .realTime
    public private(set) var demoVehicles: [DemoVehicle] = []
    @ObservationIgnored public var onSpeedChange: (DemoSpeed) -> Void = { _ in }
    @ObservationIgnored public var onChargerChange: (DemoCharger, String) -> Void = { _, _ in }
    public let appIcon = AppIcon.standard
    public let info: AppInfo
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let languageSetting: LanguageSetting

    public init(
        defaults: UserDefaults = .standard, info: AppInfo = .main,
        languageSetting: LanguageSetting = .shared
    ) {
        self.defaults = defaults
        self.info = info
        self.languageSetting = languageSetting
        let language =
            defaults.string(forKey: Key.language).flatMap(AppLanguage.init(rawValue:)) ?? .system
        languageSetting.language = language
        self.language = language
        appearance =
            defaults.string(forKey: Key.appearance).flatMap(Appearance.init(rawValue:)) ?? .system
    }

    public var locale: Locale { languageSetting.locale }

    func setDemoState(speed: DemoSpeed, vehicles: [DemoVehicle]) {
        self.speed = speed
        demoVehicles = vehicles
    }

    private enum Key {
        static let appearance = "taycancompanion.settings.appearance"
        static let language = "taycancompanion.settings.language"
        static let systemLanguages = "AppleLanguages"
    }
}
