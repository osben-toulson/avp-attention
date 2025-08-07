///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import SwiftUI

struct ImmersiveControls: View {
    @Environment(AppModel.self) private var model
    @Environment(SceneOneModel.self) private var sceneOneModel
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @Environment(\.dismissWindow) private var dismissWindow

    var body: some View {
        NavigationSplitView {
            VStack {
                Text("Experiment Ready...")

                Divider()

                Button {
                    Task {
                        await dismissImmersiveSpace()
                    }
                } label: {
                    Text("Exit Experiment")
                }
            }
            .frame(width: 400, height: 125)

        } detail: {
            switch model.immersiveSceneNames[model.selectedSceneIndex] {
            case "ImmersiveOne":
                SceneOneMenuView()
            case "ImmersiveTwo":
                SceneTwoMenuView()
            case "ImmersiveThree":
                SceneThreeMenuView()
            default:
                Text("Empty Menu Scene")
            }
        }
        .frame(minWidth: 700, minHeight: 500)
    }
}

#Preview {
    ImmersiveControls()
        .environment(AppModel(selectedSceneIndex: 0))
        .environment(SceneOneModel())
}
