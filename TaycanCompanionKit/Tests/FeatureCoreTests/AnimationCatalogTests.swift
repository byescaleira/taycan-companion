import TaycanCompanionResource
import Testing

@testable import FeatureCore

struct AnimationCatalogTests {
    @Test(arguments: TaycanCompanionAnimation.allCases)
    func everyAnimationIsEmbedded(animation: TaycanCompanionAnimation) {
        #expect(TaycanCompanionResourceAnimation.json(named: animation.rawValue) != nil)
    }

    @Test func everyGuideHasACategoryWithItself() {
        for guide in Guide.allCases {
            #expect(guide.category.guides.contains(guide))
        }
    }
}
