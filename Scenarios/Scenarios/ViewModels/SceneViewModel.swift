//
//  SceneViewModel.swift
//  Scenarios
//
//  Created by Osben Toulson on 6/26/25. Additional work by Alex Galvez-Vega
//
// Parent class for SceneViewModels

import SwiftUI
import RealityKit

class SceneViewModel {
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @Environment(AppModel.self) private var appModel
    
    var sceneName: String { get { fatalError() } } // child *must* override
    var targetInteractionCount: Int = 0
    let waitTimeInNanoseconds: UInt64 = 3_000_000_000

    func handleTapGesture(value: EntityTargetValue<SpatialTapGesture.Value>) {
        print("Handling tap gesture")
    }

    func handleGazeGesture() {
        // Optional override
    }

    func load(for sceneEntity: Entity) {
        print("Loading scene entity: " + sceneEntity.name)
    }

    func applyHoverEffect(
        to entity: Entity,
        color: UIColor = .white,
        strength: Float = 0.9
    ) {
        let highlightStyle = HoverEffectComponent.HighlightHoverEffectStyle(
            color: color,
            strength: strength
        )
        let hoverEffect = HoverEffectComponent(.highlight(highlightStyle))
        entity.components.set(hoverEffect)
    }
    
    func showIntroText(on sceneEntity: Entity) {
        let headAnchor = AnchorEntity(.head)
        let textMesh = MeshResource.generateText(
            "TAP THE RED TARGETS",
            extrusionDepth: 0.01,
            font: .systemFont(ofSize: 0.05, weight: .bold),
            containerFrame: CGRect(origin: .zero, size: CGSize(width: 1.0, height: 0.3)),
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )
        let textMaterial = SimpleMaterial(color: .darkGray, isMetallic: false)
        let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterial])
        textEntity.transform.translation = [-0.5, 0, -0.5]
        headAnchor.addChild(textEntity)
        sceneEntity.addChild(headAnchor)

        Task {
            try await Task.sleep(nanoseconds: waitTimeInNanoseconds)
            await fadeOutAndRemove(headAnchor, textEntity)
        }
    }
    
    func closeScene() {
        Task {
            // Triggers a runtime warning, so it would be better to handle this in the view
            // via an exit button or something similar
            await dismissImmersiveSpace()
        }
    }

    private func fadeOutAndRemove(_ anchor: AnchorEntity, _ textEntity: ModelEntity) async {
        let fadeDuration: TimeInterval = 1.0
        let steps = 60
        for step in 0..<steps {
            let fraction = Float(step) / Float(steps)
            let alpha = CGFloat(1.0 - fraction)
            DispatchQueue.main.async {
                if var mat = textEntity.model?.materials.first as? SimpleMaterial {
                    mat.color.tint = UIColor.darkGray.withAlphaComponent(alpha)
                    textEntity.model?.materials = [mat]
                }
            }
            try? await Task.sleep(nanoseconds: UInt64(fadeDuration * 1_000_000_000 / Double(steps)))
        }
        
        DispatchQueue.main.async {
            anchor.removeFromParent()
        }
    }
}
