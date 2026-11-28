import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
final class AboutModel {
    let lottieURL = URL(string: "https://github.com/airbnb/lottie-ios")

    var shareMessage: String { String(appLocalized: "I'm using TaycanCompanion. Take a look.") }
}
