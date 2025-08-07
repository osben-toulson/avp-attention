
import SwiftUI

struct PreviewVolumetricButton: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow

    var index: Int
    var label: String

    var body: some View {
        HStack {
            
            Button (label) {
                debugPrint("open: " + appModel.previewSceneNames[index])
                appModel.selectedSceneIndex = index
            }
            .fontWeight(.semibold)
            
            Button("Start", systemImage: "play") {
                appModel.selectedSceneIndex = index
                debugPrint("start scene" + appModel.immersiveSceneNames[index])
                
                // TODO: Go into immersive space
            }
            .disabled(appModel.immersiveSpaceState == .inTransition)
            .frame(alignment: .center)
            .labelStyle(.iconOnly)
        }
    }
}
