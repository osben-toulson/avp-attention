///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Garcia
///

import SwiftUI
import RealityKit

@MainActor
@Observable

class AppModel {
    let immersiveSpaceID = "DEVCOMImmersiveSpace"

    enum ImmersiveSpaceState {
        case closed
        case inTransition
        case open

        var isOpen: Bool {
            switch self {
            case .closed, .inTransition: return false
            case .open: return true
            }
        }
    }

    let previewSceneNames: [String] = [ "VolumetricPreviewOne", "VolumetricPreviewTwo", "VolumetricPreviewThree" ,"VolumetricPreviewFour" ]
    let immersiveSceneNames: [String] = [ "ImmersiveOne", "ImmersiveTwo", "ImmersiveThree", "ImmersiveFour" ]
    var immersiveSpaceState = ImmersiveSpaceState.closed
    var selectedSceneIndex: Int = 0
    
    init() {}    
    init(selectedSceneIndex: Int) {
        self.selectedSceneIndex = selectedSceneIndex
    }
}
