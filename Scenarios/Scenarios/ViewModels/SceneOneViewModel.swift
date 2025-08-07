///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import SwiftUI
import RealityKit

final class SceneOneViewModel: SceneViewModel {
    override var sceneName: String { "ImmersiveOne" }
    private let targetCount = 3
    private let nonTargetCount = 12
    private let yOffset: Float = 2.0
    private let zOffset: Float = -2.0
    private var spheres = [Sphere]()
    private var availableNonTargetColors = [UIColor]()
    private var startTime: Date?
    private var tapTimes = [TimeInterval]()
    private var hasShownIntro = false
    private var roundCount = 0
    private let maxRounds = 3

    private let allNonTargetUIColors: [UIColor] = [
        .systemBlue, .systemGreen, .systemYellow, .systemPurple,
        .systemOrange, .systemPink, .brown, .systemGray,
        .systemGray2, .systemIndigo, .systemTeal, .cyan
    ]

    override func load(for sceneEntity: Entity) {
        startTime = Date()
        tapTimes.removeAll()

        if !hasShownIntro {
            hasShownIntro = true
            showIntroText(on: sceneEntity)
        }

        if roundCount < maxRounds {
            if spheres.isEmpty {
                availableNonTargetColors = Array(allNonTargetUIColors.prefix(nonTargetCount))
                loadSpheres(using: sceneEntity)
            }
            randomizeSpherePositions()
        }
    }

    override func handleTapGesture(
        value: EntityTargetValue<SpatialTapGesture.Value>
    ) {
        guard let sphere = Sphere.getSphere(entity: value.entity) else { return }

        if let start = startTime {
            let elapsed = Date().timeIntervalSince(start)
            tapTimes.append(elapsed)
            print("Tap at: \(String(format: "%.3f", elapsed)) seconds")
        }

        if sphere.isTarget {
            value.entity.isEnabled = false
            targetInteractionCount += 1
        }

        if targetInteractionCount >= targetCount {
            roundCount += 1
            print("Round \(roundCount) completed. Tap times: \(tapTimes)")
            targetInteractionCount = 0

            if roundCount < maxRounds {
                clearAndRestart(using: value.entity.parent ?? value.entity)
            } else {
                print("Game over after \(maxRounds) rounds.")
                closeScene()
            }
        }
    }

    private func loadSpheres(using sceneEntity: Entity) {
        guard let template = sceneEntity.findEntity(named: "Sphere_0") as? ModelEntity,
              let mesh = template.model?.mesh else { return }

        template.isEnabled = false
        let totalCount = targetCount + nonTargetCount
        for i in 0..<totalCount {
            let isTarget = i < targetCount
            let material = createMaterial(isTarget: isTarget, index: i - targetCount)
            let newSphere = ModelEntity(mesh: mesh, materials: [material])
            newSphere.name = "sphere_\(i)"
            newSphere.generateCollisionShapes(recursive: false)
            newSphere.components.set(InputTargetComponent())
            let style = HoverEffectComponent.HighlightHoverEffectStyle(color: .white, strength: 0.9)
            newSphere.components.set(HoverEffectComponent(.highlight(style)))
            spheres.append(Sphere(entity: newSphere, isTarget: isTarget))
            sceneEntity.addChild(newSphere)
        }
    }

    private func randomizeSpherePositions() {
        Sphere.reenableAll()
        for sphere in spheres {
            var transform = sphere.entity.transform
            transform.translation = simd_float3(
                x: Float.random(in: -2...2),
                y: Float.random(in: -2...2) + yOffset,
                z: Float.random(in: -2...0) + zOffset
            )
            sphere.entity.transform = transform
        }
    }

    private func createMaterial(isTarget: Bool, index: Int) -> RealityKit.Material {
        if isTarget {
            return SimpleMaterial(color: .red, isMetallic: false)
        }
        let uiColor = availableNonTargetColors[index % availableNonTargetColors.count]
        var material = RealityKit.PhysicallyBasedMaterial()
        material.baseColor = .init(tint: .darkGray)
        material.sheen = .init(tint: .white)
        material.metallic = .init(floatLiteral: 0.0)
        material.roughness = .init(floatLiteral: 0.2)
        material.clearcoat = .init(floatLiteral: 0.3)
        material.clearcoatRoughness = .init(floatLiteral: 0.1)
        material.emissiveColor = .init(color: uiColor)
        material.emissiveIntensity = 1.0
        return material
    }

    private func clearAndRestart(using sceneEntity: Entity) {
        spheres.forEach { $0.entity.removeFromParent() }
        spheres.removeAll()
        Sphere.clearAll()
        load(for: sceneEntity)
    }
}

struct Sphere {
    let entity: Entity
    let isTarget: Bool
    init(entity: Entity, isTarget: Bool) {
        self.entity = entity
        self.isTarget = isTarget
        Sphere._all.append(self)
    }
}

extension Sphere {
    private static var _all = [Sphere]()
    static func getSphere(entity: Entity) -> Sphere? {
        return _all.first { $0.entity == entity }
    }
    static func reenableAll() {
        _all.forEach { $0.entity.isEnabled = true }
    }
    static func clearAll() {
        _all.removeAll()
    }
}
