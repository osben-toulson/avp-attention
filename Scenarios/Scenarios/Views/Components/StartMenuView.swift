///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import SwiftUI

enum Scenes {
    case scene1, scene2, scene3, scene4
    var id: Self { self }
    var sceneIndex: Int {
        switch self {
        case .scene1: return 0
        case .scene2: return 1
        case .scene3: return 2
        case .scene4: return 3
        }
    }
}

enum VolumetricScene: String {
    case VolumetricPreviewOne,
         VolumetricPreviewTwo,
         VolumetricPreviewThree,
         VolumetricPreviewFour
    var id: Self { self }
}

struct StartMenuView: View {

    @Environment(AppModel.self) private var appModel
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @State private var selectedScene = Scenes.scene1

    var body: some View {

        VStack(spacing: 30) {

            Image("LoneSoldier")
                .resizable()
                .scaledToFill()
                .frame(width: 280, height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 40))
                .shadow(radius: 8)
                .offset(z: 10)

            Text("Select Level:")
                .font(.title)
                .bold()
                .shadow(radius: 5)
                .gradientColor()

            Picker("Scene", selection: $selectedScene) {
                Text("Scene A").tag(Scenes.scene1)
                Text("Scene B").tag(Scenes.scene2)
                Text("Scene C").tag(Scenes.scene3)
                //Text("Scene D").tag(Scenes.scene4) // Removed scene
            }
            .pickerStyle(.menu)
            .onChange(of: selectedScene) {
                appModel.selectedSceneIndex = selectedScene.sceneIndex
            }

            Button("Start", systemImage: "play") {
                Task {
                    debugPrint(
                        "Start "
                            + appModel.immersiveSceneNames[
                                selectedScene.sceneIndex
                            ]
                    )
                    if appModel.immersiveSpaceState == .open {
                        await dismissImmersiveSpace()
                    } else {
                        await openImmersiveSpace(id: appModel.immersiveSpaceID)
                    }
                }
            }
            .labelStyle(.automatic)
        }
        .padding(30)
        .onAppear() {
            appModel.selectedSceneIndex = selectedScene.sceneIndex
        }
    }
}
