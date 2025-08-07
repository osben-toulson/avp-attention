/*
 Abstract:
 When the user starts the game the first wall detected (based on eye gaze) will act as an anchor. A blocker will first appear with a colored cue that orients the user to focus their attention in a direction. From there, the blocker will disappear and the user will need to find and tap the cue target and one extra, non-cued target
 
 Authors:
    Alex Galvez-Vega
    Osben Toulson
*/

import RealityKit
import RealityKitContent
import SwiftUI
import simd

final class SceneThreeViewModel: SceneViewModel {
    
    override var sceneName: String { "ImmersiveThree" }
    private let waitTime = 2.0
    private let maxRounds = 3
    private var currentRound = 0
    private var anchor: AnchorEntity?
    private var isInitialLoad = false
    private var hasShownIntro = false
    private weak var sceneEntityRef: Entity?
    private var startTime: Date?
    private var conversionTimes = [TimeInterval]()
    private var canvasEntity: ModelEntity?
    private var blocker: ModelEntity?
    private var nonFriendlySpheres = Set<Entity>()
    private var nonFriendlyPositions = [SIMD3<Float>]()

    override func load(for sceneEntity: Entity) {
        if !hasShownIntro {
            hasShownIntro = true
            showIntroText(on: sceneEntity)
        }

        guard currentRound < maxRounds else {
            clearAll(sceneEntity)
            closeScene()
            return
        }
        
        currentRound += 1
        sceneEntityRef = sceneEntity
        nonFriendlySpheres.removeAll()
        nonFriendlyPositions.removeAll()
        conversionTimes.removeAll()

        if !isInitialLoad {
            let wallAnchor = AnchorEntity(
                .plane(.vertical, classification: .wall, minimumBounds: [0.2, 0.2])
            )
            wallAnchor.name = "WallAnchor"
            wallAnchor.anchoring.trackingMode = .once
            sceneEntity.addChild(wallAnchor)
            anchor = wallAnchor
            isInitialLoad = true
        } else {
            anchor?.children.forEach { $0.removeFromParent() }
        }
        guard let wallAnchor = anchor else { return }

        let width: Float = 2.5, height: Float = 1.5
        let plane = MeshResource.generatePlane(width: width, depth: height)
        let canvasMat = SimpleMaterial(color: .blue, isMetallic: false)
        let forward = wallAnchor.transformMatrix(relativeTo: nil).columns.2
        let normal = normalize(SIMD3<Float>(forward.x, forward.y, forward.z))
        let planeEntity = ModelEntity(mesh: plane, materials: [canvasMat])
        planeEntity.name = "canvas"
        planeEntity.position = SIMD3(0, -0.5, 0) + normal * 0.05
        wallAnchor.addChild(planeEntity)
        canvasEntity = planeEntity

        let blockerMat = SimpleMaterial(color: .black, isMetallic: false)
        let blockerEntity = ModelEntity(mesh: plane, materials: [blockerMat])
        blockerEntity.name = "VisionBlocker"
        blockerEntity.position = [0, 0.5, 0]
        planeEntity.addChild(blockerEntity)
        blocker = blockerEntity

        DispatchQueue.main.asyncAfter(deadline: .now() + waitTime) { [weak self] in
            blockerEntity.removeFromParent()
            self?.startTime = Date()
            print("[SceneThree] Blocker removed, timer started")
        }

        let gridParent = Entity()
        gridParent.name = "GridParent"
        gridParent.position = [0, 0, 0.05]
        planeEntity.addChild(gridParent)

        Task { @MainActor in
            do {
                let scene = try await Entity(named: "Sphere", in: realityKitContentBundle)
                guard let original = scene.findEntity(named: "Cube") as? ModelEntity else { return }
                let cols = 6, rows = 4, total = cols * rows
                let spacingX: Float = 0.3, spacingZ: Float = 0.3
                let friendlyMat = SimpleMaterial(color: .systemTeal, isMetallic: false)
                let badMat = SimpleMaterial(color: .systemRed, isMetallic: false)
                let badSet = Set((0..<total).shuffled().prefix(2))
                let totalW = spacingX * Float(cols - 1), totalH = spacingZ * Float(rows - 1)
                let startX = -totalW / 2, startZ = -totalH / 2

                for idx in 0..<total {
                    let clone = original.clone(recursive: true)
                    let row = idx / cols, col = idx % cols
                    clone.position = [startX + Float(col) * spacingX, 0, startZ + Float(row) * spacingZ]
                    let isBad = badSet.contains(idx)
                    clone.model?.materials = [isBad ? badMat : friendlyMat]
                    if isBad {
                        nonFriendlySpheres.insert(clone)
                        nonFriendlyPositions.append(clone.position)
                    }
                    clone.components.set(InputTargetComponent())
                    clone.generateCollisionShapes(recursive: true)
                    let style = HoverEffectComponent.HighlightHoverEffectStyle(
                        color: .white,
                        strength: 0.9
                    )
                    clone.components.set(HoverEffectComponent(.highlight(style)))
                    gridParent.addChild(clone)
                }

                if let pos = nonFriendlyPositions.first, let blk = blocker {
                    let bs = original.clone(recursive: true)
                    bs.position = pos
                    bs.model?.materials = [badMat]
                    blk.addChild(bs)
                }
            } catch {
                print("[SceneThree] Failed to load 'Sphere': \(error)")
            }
        }
    }

    override func handleTapGesture(value: EntityTargetValue<SpatialTapGesture.Value>) {
        let entity = value.entity
        guard nonFriendlySpheres.contains(entity), let start = startTime else { return }
        conversionTimes.append(Date().timeIntervalSince(start))
        let friendly = SimpleMaterial(color: .systemTeal, isMetallic: false)
        if let m = entity as? ModelEntity { m.model?.materials = [friendly] }
        entity.components.remove(HoverEffectComponent.self)
        entity.components.remove(InputTargetComponent.self)
        nonFriendlySpheres.remove(entity)
        if nonFriendlySpheres.isEmpty {
            print("Round \(currentRound) converted. Times: \(conversionTimes)")
            resetGame()
        }
    }

    private func resetGame() {
        guard let scene = sceneEntityRef else { return }
        load(for: scene)
    }

    private func clearAll(_ sceneEntity: Entity) {
        anchor?.removeFromParent()
        nonFriendlySpheres.removeAll()
        nonFriendlyPositions.removeAll()
        conversionTimes.removeAll()
    }
}
