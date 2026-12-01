import Foundation
import Observation
import TaycanCompanionDomain

@MainActor @Observable
final class AboutModel {
    let lottieURL = URL(string: "https://github.com/airbnb/lottie-ios")
    let modelURL = URL(
        string:
            "https://sketchfab.com/3d-models/2019-porsche-taycan-010308f940c342ae919abc776dac13e9")

    var shareMessage: String {
        String(
            appLocalized:
                "Take a look at the Taycan Companion Concept, an unofficial EV companion demo.")
    }
}
