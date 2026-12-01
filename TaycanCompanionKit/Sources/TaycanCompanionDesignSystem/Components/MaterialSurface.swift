import SwiftUI

public enum ConceptMaterial: Sendable, CaseIterable {
    case brushedAluminum, titanium
}

public struct MaterialSurface<S: InsettableShape>: View {
    @Environment(\.materialTilt) private var tilt
    @Environment(\.materialTime) private var fixedTime
    @Environment(\.flatControls) private var flatControls
    @Environment(\.colorSchemeContrast) private var contrast
    private let material: ConceptMaterial
    private let tint: Color
    private let shape: S

    public init(material: ConceptMaterial, tint: Color, shape: S) {
        self.material = material
        self.tint = tint
        self.shape = shape
    }

    public var body: some View {
        if flatControls {
            shape.fill(Color.materialBase).overlay(shape.fill(tint.opacity(.opacityTint)))
        } else {
            shape.fill(Color.materialBase)
                .visualEffect { [material, tint, tilt, fixedTime, contrast] content, proxy in
                    content.colorEffect(
                        Self.shader(
                            material, size: proxy.size, tilt: tilt, time: fixedTime ?? 0,
                            tint: tint, shine: contrast == .increased ? 0 : 1))
                }
                .clipShape(shape)
        }
    }

    nonisolated static func shader(
        _ material: ConceptMaterial, size: CGSize, tilt: SIMD2<Float>, time: Double, tint: Color,
        shine: Float
    ) -> Shader {
        let arguments: [Shader.Argument] = [
            .float2(size), .float2(CGFloat(tilt.x), CGFloat(tilt.y)), .float(time), .color(tint),
            .float(shine),
        ]
        let name =
            switch material {
            case .brushedAluminum: "brushedAluminum"
            case .titanium: "titanium"
            }
        let function = ShaderFunction(library: .bundle(.module), name: name)
        return Shader(function: function, arguments: arguments)
    }
}

extension Color {
    static let materialBase = Color(light: 0xAEB4BC, dark: 0x2B2E33)
}
