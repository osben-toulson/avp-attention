///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import RealityKit
import RealityKitContent
import SwiftUI

struct MainMenuView: View {
    @Environment(AppModel.self) private var model
    @State private var isOptionsMenuVisible: Bool = false

    var body: some View {
        if !model.immersiveSpaceState.isOpen {
            TabView {
                Tab("Attention", systemImage: "eye") {
                    NavigationSplitView {
                        StartMenuView()
                    } detail: {
                        StartMenuPreviewView()
                    }
                }

                Tab(
                    "Visualization",
                    systemImage: "circle.bottomrighthalf.pattern.checkered"
                ) {
                    VisualizationsMenuView()
                }

                Tab("Options", systemImage: "gear") {
                    OptionsMenuView()
                }
            }
            .opacity(model.immersiveSpaceState.isOpen ? 0 : 1)
        }
    }
}

#Preview(windowStyle: .plain) {
    MainMenuView()
        .environment(AppModel())
}
