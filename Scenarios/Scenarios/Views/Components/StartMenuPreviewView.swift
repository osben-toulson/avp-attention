
import SwiftUI
import RealityKit
import RealityKitContent

struct StartMenuPreviewView: View {
    @Environment(AppModel.self) private var model
    
    var body: some View {
        let modelSize: CGFloat = 300
        
        VStack {
            Text("AVP Attention Research")
                .font(.system(size: 48, weight: .bold))
                .shadow(color: .yellow.opacity(0.5), radius: 8, x: 0, y: 2)
                .padding(.bottom, 150)
                .gradientColor()
            
            Model3D(named: model.previewSceneNames[model.selectedSceneIndex], bundle: realityKitContentBundle) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let resolvedModel3D):
                    resolvedModel3D
                        .resizable()
                        .scaledToFit()
                case .failure(let error):
                    Text(error.localizedDescription)
                default:
                    Text("Error")
                }
            }
            .frame(width: modelSize, height: modelSize)
            .rotation3DEffect(.degrees(-18), axis: .x)
            .rotation3DEffect(.degrees(-18), axis: .y)
            .rotation3DEffect(.degrees(18), axis: .z)
            .offset(z: 50)
        }
    }
}
