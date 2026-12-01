import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
final class AboutModel {
    let lottieURL = URL(string: "https://github.com/airbnb/lottie-ios")

    var shareMessage: String {
        String(
            appLocalized:
                "Take a look at the Taycan Companion Concept, an unofficial EV companion demo.")
    }
}
