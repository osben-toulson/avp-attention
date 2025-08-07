///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import ARKit
import RealityKit
import RealityKitContent
import SwiftUI

struct ImmersiveView: View {

    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(AppModel.self) private var appModel

    let headAnchorRoot: Entity = Entity()
    let headAnchorEntitiesRoot: Entity = Entity()

    var body: some View {
        let scene = getScene()

        RealityView { content in
            // Add content from the scene
            if let immersiveContentEntity = try? await Entity(
                named: scene.sceneName,
                in: realityKitContentBundle
            ) {
                content.add(immersiveContentEntity)
                scene.load(for: immersiveContentEntity)
            }

            print("Scene: " + scene.sceneName)
            switch scene.sceneName {
            case "ImmersiveOne":
                break
            case "ImmersiveTwo":
                await showExampleModel(content: content)
                break
            case "ImmersiveThree":
                break
            default: break
            }
        }
        .gesture(
            SpatialTapGesture(
                coordinateSpace: .immersiveSpace
            )
            .targetedToAnyEntity()
            .onEnded { value in
                scene.handleTapGesture(value: value)
            }
        )
    }

    private func getScene() -> SceneViewModel {
        switch appModel.selectedSceneIndex {
        case 0:
            return SceneOneViewModel()
        case 1:
            return SceneTwoViewModel()
        case 2:
            return SceneThreeViewModel()
        case 3:
            return SceneFourViewModel()
        default:
            fatalError(
                "Unsupported scene index: "
                    + String(appModel.selectedSceneIndex)
            )
        }
    }

    private func showExampleModel(content: RealityViewContent) async {
        // Load the usdz entity
        let refObjURL = Bundle.main.url(
            forResource: "Lego",
            withExtension: ".usdz"
        )
        let legoEntity = try? await Entity.init(contentsOf: refObjURL!)
        let headAnchor = AnchorEntity(.head)

        headAnchor.name = "headAnchor"
        headAnchor.anchoring.trackingMode = .once
        
        headAnchorRoot.children.removeAll()
        headAnchorEntitiesRoot.children.removeAll()
        headAnchorRoot.addChild(headAnchor)
        headAnchorEntitiesRoot.addChild(legoEntity!)

        legoEntity?.components.set(OpacityComponent(opacity: 0.5))
        legoEntity?.setPosition(
            [0.5, 0, -1],
            relativeTo: headAnchorEntitiesRoot
        )
        headAnchor.addChild(headAnchorEntitiesRoot)

        // Rotate lego on frame update
        let rotationSystem = RotationSystem()
        _ = content.subscribe(to: SceneEvents.Update.self) { event in
            rotationSystem.update(with: Float(event.deltaTime), on: legoEntity!)
        }

        _ = content.subscribe(to: SceneEvents.AnchoredStateChanged.self) {
            event in
            if event.anchor.name == "Lego0" || event.anchor.name == "Lego1" {
                headAnchor.removeFromParent()
            }
        }

        content.add(headAnchorRoot)
    }
}

// A simple rotation system
class RotationSystem {
    var rotationSpeed: Float = 0.5

    func update(with deltaTime: Float, on entity: Entity) {
        var rotation = entity.transform.rotation
        let rotationAmount = simd_quatf(
            angle: rotationSpeed * deltaTime,
            axis: SIMD3(0, 1, 0)
        )
        rotation = rotationAmount * rotation
        entity.transform.rotation = rotation
    }
}
