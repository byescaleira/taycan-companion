import FeatureCore
import RealityKit
import SwiftUI
import TaycanCompanionDesignSystem
import TaycanCompanionDomain
import TaycanCompanionResource

struct VehicleStage: View {
    static let threeQuarter: Float = -0.6
    static let idleSpeed: Float = .pi / 30
    static let actionStep: Float = .pi / 12
    nonisolated static let paintNames = ["paint", "body", "carpaint"]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.scenePhase) private var scenePhase
    @State private var yaw = Self.threeQuarter
    @State private var dragStart: Float?
    @State private var model: Entity?
    @State private var failed = false
    let vehicleName: String
    let paint: Color
    let light: LightBarState
    let fraction: Double

    var body: some View {
        ZStack(alignment: .bottom) {
            MaterialSurface(
                material: .titanium, tint: paint,
                shape: RoundedRectangle(cornerRadius: .radiusGroup, style: .continuous))
            if let model {
                TimelineView(.animation(paused: !spins)) { context in
                    RealityView { content in
                        content.add(Self.scene(model))
                    } update: { content in
                        let angle =
                            spins
                            ? yaw + Float(context.date.timeIntervalSinceReferenceDate)
                                .truncatingRemainder(dividingBy: 2 * .pi) * Self.idleSpeed : yaw
                        model.orientation = simd_quatf(angle: angle, axis: SIMD3(0, 1, 0))
                    }
                }
                .gesture(rotation)
                .onTapGesture(count: 2) { yaw = Self.threeQuarter }
            }
            LightBar(fraction: fraction, limit: nil, state: light, color: paint)
                .padding(.horizontal, .spaceXL)
                .padding(.bottom, .spaceL)
        }
        .frame(height: sizeClass == .regular ? .stageHeightLarge : .stageHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("3D model of the \(vehicleName)"))
        .accessibilityHint(Text("Drag to rotate"))
        .accessibilityAction(named: Text("Rotate left")) { yaw -= Self.actionStep }
        .accessibilityAction(named: Text("Rotate right")) { yaw += Self.actionStep }
        .task { await load() }
    }

    private var spins: Bool {
        dragStart == nil && !reduceMotion && scenePhase == .active && !MotionBudget.isConstrained
    }

    private var rotation: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let start = dragStart ?? yaw
                dragStart = start
                yaw = start + Float(value.translation.width) * 0.01
            }
            .onEnded { _ in dragStart = nil }
    }

    private func load() async {
        guard model == nil, !failed else { return }
        guard TaycanCompanionResourceImage.hasModel(TaycanCompanionResourceImage.taycanModel)
        else {
            failed = true
            return
        }
        do {
            let entity = try await Entity(
                named: TaycanCompanionResourceImage.taycanModel,
                in: TaycanCompanionResourceImage.bundle)
            Self.applyPaint(UIColor(paint), to: entity)
            entity.components.set(GroundingShadowComponent(castsShadow: true))
            model = entity
        } catch {
            failed = true
        }
    }

    nonisolated static func isPaintable(_ name: String) -> Bool {
        let lowered = name.lowercased()
        return paintNames.contains { lowered.contains($0) }
    }

    static func applyPaint(_ color: UIColor, to entity: Entity) {
        if isPaintable(entity.name), var component = entity.components[ModelComponent.self] {
            component.materials = component.materials.map { material in
                guard var physical = material as? PhysicallyBasedMaterial else { return material }
                physical.baseColor = .init(tint: color)
                return physical
            }
            entity.components.set(component)
        }
        for child in entity.children {
            applyPaint(color, to: child)
        }
    }

    static func scene(_ model: Entity) -> Entity {
        let root = Entity()
        let bounds = model.visualBounds(relativeTo: nil)
        let size = max(bounds.extents.x, bounds.extents.z, 0.001)
        model.scale = SIMD3(repeating: 1.6 / size)
        model.position = -bounds.center * model.scale
        root.addChild(model)
        let light = DirectionalLight()
        light.light.intensity = 3000
        light.shadow = DirectionalLightComponent.Shadow()
        light.look(at: .zero, from: SIMD3(1, 2, 1.5), relativeTo: nil)
        root.addChild(light)
        let camera = PerspectiveCamera()
        camera.look(at: SIMD3(0, 0, 0), from: SIMD3(0, 0.45, 2.1), relativeTo: nil)
        root.addChild(camera)
        return root
    }
}
