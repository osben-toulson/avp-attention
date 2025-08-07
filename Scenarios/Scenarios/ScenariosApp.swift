import SwiftUI

@main
struct ScenariosApp: App {

    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.openWindow) private var openWindow
    @State private var appModel = AppModel()
    @State private var sceneOneModel = SceneOneModel()
    @State private var isVisible: Bool = false

    var body: some Scene {

        WindowGroup(id: "main") {
            MainMenuView()
                .environment(appModel)
        }
        .windowStyle(.plain)

        ImmersiveSpace(id: appModel.immersiveSpaceID) {
            ImmersiveView()
                .environment(appModel)
                .environment(sceneOneModel)
                .onAppear {
                    appModel.immersiveSpaceState = .open
                    dismissWindow(id: "main")
                }
                .onDisappear {
                    appModel.immersiveSpaceState = .closed
                    openWindow(id: "main")
                }
        }
        .immersionStyle(selection: .constant(.mixed), in: .mixed)
    }
}
