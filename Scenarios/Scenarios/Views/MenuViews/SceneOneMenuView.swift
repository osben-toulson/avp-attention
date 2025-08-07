///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import Foundation
import RealityKit
import SwiftUI

struct SceneOneMenuView: View {
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(SceneOneModel.self) private var appModel

    @State private var selectedDifficulty: Int = 1
    @State private var offsetX: Float = 0.5
    @State private var offsetY: Float = 0.5
    @State private var offsetZ: Float = 0.5

    var body: some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()

            VStack(spacing: 30) {
                Text("Scene 1 Start Menu")
                    .font(.system(size: 48, weight: .bold))
                    .shadow(color: .yellow.opacity(0.5), radius: 8, x: 0, y: 2)
                    .padding(.top, 30)
                    .gradientColor()

                VStack(spacing: 20) {
                    Text("Select Difficulty")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)

                    HStack(spacing: 20) {
                        difficultyButton(label: "Level 1", level: 1)
                        difficultyButton(label: "Level 2", level: 2)
                        difficultyButton(label: "Level 3", level: 3)
                    }
                }

                VStack(alignment: .leading, spacing: 15) {
                    Text("Adjust Offset Range (±)")
                        .font(.title3)
                        .bold()
                        .foregroundColor(.white)

                    simpleSlider(label: "X Offset", value: $offsetX)
                    simpleSlider(label: "Y Offset", value: $offsetY)
                    simpleSlider(label: "Z Offset", value: $offsetZ)
                }
                .frame(width: 450)
                .padding()

                VStack(spacing: 20) {
                    Button("Start Experiment") {
                        if let sphereGroup = appModel.sphereGroupEntity {
                            startSceneOne(
                                group: sphereGroup,
                                difficulty: selectedDifficulty,
                                offsetX: offsetX,
                                offsetY: offsetY,
                                offsetZ: offsetZ
                            )

                            dismissWindow(id: "immersiveControl")
                        } else {
                            print("Sphere group not loaded yet.")
                        }
                    }

                    Button("Quit App") {
                        exit(0)
                    }
                }
                .frame(maxWidth: 600)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .gradientColor()
            }
            .padding(.bottom, 30)
        }
        .shadow(radius: 8)
        .padding()
    }

    private func difficultyButton(label: String, level: Int) -> some View {
        Button(action: {
            selectedDifficulty = level
        }) {
            Text(label)
                .padding()
                .frame(minWidth: 100)
                .background(
                    selectedDifficulty == level ? Color.yellow : Color.gray
                )
                .foregroundColor(.black)
                .cornerRadius(10)
        }
    }

    private func simpleSlider(label: String, value: Binding<Float>) -> some View
    {
        VStack(alignment: .leading) {
            Text(
                "\(label): -\(String(format: "%.2f", value.wrappedValue)) to +\(String(format: "%.2f", value.wrappedValue))"
            )
            .foregroundColor(.white)

            Slider(value: value, in: 0...1.5, step: 0.05)
        }
    }

    private func startSceneOne(
        group: Entity,
        difficulty: Int,
        offsetX: Float,
        offsetY: Float,
        offsetZ: Float
    ) {
        group.isEnabled = true

        let origin = group.transform.translation
        let spheres = group.children
        let numberOfSpheres: Int

        switch difficulty {

        case 1: numberOfSpheres = min(5, spheres.count)

        case 2: numberOfSpheres = min(10, spheres.count)

        case 3: numberOfSpheres = spheres.count

        default: numberOfSpheres = min(5, spheres.count)

        }

        let selectedSpheres = Array(spheres.prefix(numberOfSpheres))

        for sphere in selectedSpheres {

            let minimumDistance: Float = 0.25

            let randomOffsetX = Float.random(in: -offsetX...offsetX)
            let randomOffsetY = Float.random(in: -offsetY...offsetY)
            let randomOffsetZ = Float.random(in: -offsetZ...offsetZ)

            var newTransform = sphere.transform
            newTransform.translation = [
                origin.x + minimumDistance + randomOffsetX,
                origin.y + minimumDistance + randomOffsetY,
                origin.z + minimumDistance + randomOffsetZ,
            ]
            sphere.transform = newTransform

            sphere.isEnabled = true
            sphere.components.set(InputTargetComponent())
            sphere.generateCollisionShapes(recursive: false)
        }

        let unusedSpheres = spheres.filter { !selectedSpheres.contains($0) }
        for sphere in unusedSpheres {
            sphere.isEnabled = false
            sphere.components.remove(InputTargetComponent.self)
        }
    }
}

#Preview {
    SceneOneMenuView()
        .environment(SceneOneModel())
}
