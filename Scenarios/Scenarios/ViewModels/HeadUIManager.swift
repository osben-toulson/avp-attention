// Abstract: Logic for handling head locked messages
// Written by Alex

import Foundation
import RealityKit
import UIKit

final class HHeadUIManager {
    static func showIntroText(on sceneEntity: Entity, text: String = "TAP THE RED TARGETS") {
        let headAnchor = AnchorEntity(.head)

        let textMesh = MeshResource.generateText(
            text,
            extrusionDepth: 0.01,
            font: .systemFont(ofSize: 0.05, weight: .bold),
            containerFrame: CGRect(origin: .zero, size: CGSize(width: 1.0, height: 0.3)),
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )

        let textMaterial = SimpleMaterial(color: .darkGray, isMetallic: false)
        let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterial])
        textEntity.name = "headText"
        textEntity.transform.translation = [-0.5, 0, -0.5]

        headAnchor.addChild(textEntity)
        sceneEntity.addChild(headAnchor)

        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            await fadeOutAndRemove(anchor: headAnchor, textEntity: textEntity)
        }
    }

    private static func fadeOutAndRemove(anchor: AnchorEntity, textEntity: ModelEntity) async {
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
