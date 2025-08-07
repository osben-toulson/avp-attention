




import RealityKit
import RealityKitContent
import SwiftUI
import simd

final class SceneFourViewModel: SceneViewModel {
    override var sceneName: String { "ImmersiveFour" }

    private var hasShownIntro = false
    private var isInitialLoad  = false
    private var anchor: AnchorEntity?
    private var canvasEntity: ModelEntity?
    private var blocker: ModelEntity?
    private weak var sceneEntityRef: Entity?

    override func load(for sceneEntity: Entity) {
        if !hasShownIntro {
            hasShownIntro = true
            HHeadUIManager.showIntroText(on: sceneEntity)
        }

        sceneEntityRef = sceneEntity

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
        let planeMesh = MeshResource.generatePlane(width: width, depth: height)
        let canvasMat = SimpleMaterial(color: .blue, isMetallic: false)

        let forward = wallAnchor.transformMatrix(relativeTo: nil).columns.2
        let normal  = normalize(SIMD3<Float>(forward.x, forward.y, forward.z))

        let planeEntity = ModelEntity(mesh: planeMesh, materials: [canvasMat])
        planeEntity.name     = "canvas"
        planeEntity.position = SIMD3(0, -0.5, 0) + normal * 0.05
        wallAnchor.addChild(planeEntity)
        canvasEntity = planeEntity

        let blockerMat    = SimpleMaterial(color: .black, isMetallic: false)
        let blockerEntity = ModelEntity(mesh: planeMesh, materials: [blockerMat])
        blockerEntity.name     = "VisionBlocker"
        blockerEntity.position = SIMD3(0, 0.5, 0)
        planeEntity.addChild(blockerEntity)
        blocker = blockerEntity

        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak blockerEntity] in
            blockerEntity?.removeFromParent()
            print("Blocker removed.")
        }

        Task { @MainActor in
            do {
                let sphereScene = try await Entity(named: "Sphere",
                                                  in: realityKitContentBundle)

                guard let sphere = sphereScene.findEntity(named: "Sphere")?.clone(recursive: true) else {
                    print("Could not find Sphere entity.")
                    return
                }

                sphere.position = SIMD3<Float>(0, 0, 0)

                applyAlwaysOnTopRecursively(to: sphere)

                canvasEntity?.addChild(sphere)

            } catch {
                print("Failed to load 'Sphere' scene: \(error)")
            }
        }
    }
}

private func applyAlwaysOnTopRecursively(to entity: Entity) {
    if let modelEntity = entity as? ModelEntity {
        if var modelComp = modelEntity.components[ModelComponent.self] {
            if var shaderMat = modelComp.materials.first as? ShaderGraphMaterial {
                shaderMat.readsDepth  = false
                shaderMat.writesDepth = false
                modelComp.materials[0] = shaderMat
            } else if var pbrMat = modelComp.materials.first as? PhysicallyBasedMaterial {
                pbrMat.readsDepth  = false
                pbrMat.writesDepth = false
                modelComp.materials[0] = pbrMat
            }
            modelEntity.components.set(modelComp)
        }
        let sortGroup     = ModelSortGroup(depthPass: .postPass)
        let sortGroupComp = ModelSortGroupComponent(group: sortGroup, order: 0)
        modelEntity.components.set(sortGroupComp)
    }
    for child in entity.children {
        applyAlwaysOnTopRecursively(to: child)
    }
}
