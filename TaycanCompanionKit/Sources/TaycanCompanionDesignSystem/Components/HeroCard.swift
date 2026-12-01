import SwiftUI

public struct HeroCard<Content: View>: View {
    private let material: ConceptMaterial
    private let tint: Color
    private let content: Content

    public init(material: ConceptMaterial, tint: Color, @ViewBuilder content: () -> Content) {
        self.material = material
        self.tint = tint
        self.content = content()
    }

    public var body: some View {
        content
            .padding(.vertical, .spaceL)
            .padding(.horizontal, .spaceM)
            .frame(maxWidth: .infinity)
            .background(.groupedRow, in: .rect(cornerRadius: .radiusM))
            .padding(.horizontal, .spaceM)
            .padding(.vertical, .spaceXL)
            .background {
                MaterialSurface(
                    material: material, tint: tint,
                    shape: RoundedRectangle(cornerRadius: .radiusGroup, style: .continuous)
                )
                .accessibilityHidden(true)
            }
    }
}
