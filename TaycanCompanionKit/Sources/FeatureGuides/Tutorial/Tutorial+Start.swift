import FeatureCore
import TaycanCompanionDesignSystem

extension Guide {
    static var tourPages: [TutorialPage] {
        [
            TutorialPage(
                animation: .launch, title: "Welcome to the Concept",
                message:
                    "The Vehicle tab shows the battery, the range and the state of your car. Tap the car's name to switch cars."
            ),
            TutorialPage(
                animation: .done, title: "Two Tabs",
                message: "Each tab keeps its own place, so you can switch without losing your way.",
                steps: [
                    GuideStep(
                        "car.side", color: .conceptPrimary, title: "Vehicle",
                        detail: "Battery, range and status, at a glance."),
                    GuideStep(
                        "gearshape", color: .conceptInfo, title: "Settings",
                        detail: "Appearance, language, the demo network and guides."),
                ]),
        ]
    }

    static var appearancePages: [TutorialPage] {
        [
            TutorialPage(
                animation: .editor, title: "Make It Yours",
                message:
                    "In Settings › Appearance, pick the light or dark theme. The language is in Settings › Language."
            )
        ]
    }

    static var privacyPages: [TutorialPage] {
        [
            TutorialPage(
                animation: .privacy, title: "Your Data Stays Yours",
                message:
                    "The car data is sample data from a simulated API inside the app. No account, no servers, no third parties."
            ),
            TutorialPage(
                animation: .backup, title: "Try the Network States",
                message:
                    "In Settings › Demo, switch the network to Slow, Offline or Server error to see how the app handles it."
            ),
        ]
    }
}
