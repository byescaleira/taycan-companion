import FeatureCore
import SwiftUI
import TaycanCompanionDomain

@MainActor
public struct TaycanCompanionWindow {
    public let session: SessionModel
    public let navigation: TaycanCompanionNavigation

    public init(provider: any RepositoryProvider) {
        session = SessionModel(repositories: provider.repositories)
        navigation = TaycanCompanionNavigation()
    }
}

extension View {
    public func taycanCompanionWindow(_ window: TaycanCompanionWindow) -> some View {
        environment(window.session)
            .environment(window.navigation)
    }
}
