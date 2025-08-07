import RealityKit
import RealityKitContent
import SwiftUI

enum ShaderType: String, CaseIterable, Identifiable {
    case type1, type2, type3
    var id: Self { self }

    var name: String {
        switch id {
        case .type1: return "Material1"
        case .type2: return "Material2"
        case .type3: return "Material3"
        }
    }
}

enum WallShaderType: String, CaseIterable, Identifiable {
    case type1, type2, type3
    var id: Self { self }

    var name: String {
        switch id {
        case .type1: return "WallMaterial1"
        case .type2: return "WallMaterial2"
        case .type3: return "WallMaterial3"
        }
    }
}

struct VisualizationsMenuView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismissWindow) var dismissWindow
    @State private var shaderType: ShaderType = ShaderType.type1
    @State private var wallShaderType: WallShaderType = WallShaderType.type1
    
//    @State private var material1: ShaderGraphMaterial?
//    @State private var material2: ShaderGraphMaterial?
//    @State private var material3: ShaderGraphMaterial?
    @State var materials: [ShaderGraphMaterial]?

    var body: some View {
        HStack {
            ZStack {
                Color.black.opacity(0.6)
                
                VStack(spacing: 0) {
                    Text("Visualizations")
                        .font(.system(size: 42, weight: .bold))
                        .shadow(
                            color: .yellow.opacity(0.5),
                            radius: 8,
                            x: 0,
                            y: 2
                        )
                        .padding(.top)
                        .gradientColor()

                    Spacer()

                    VStack(alignment: .center, spacing: 10) {
                        Text("Object")
                        Picker("ObjectShade", selection: $shaderType) {
                            Text("Type1").tag(ShaderType.type1)
                            Text("Type2").tag(ShaderType.type2)
                            Text("Type3").tag(ShaderType.type3)
                        }
                        .pickerStyle(.segmented)
                        .padding(5)
                        .foregroundStyle(.selection)

                        Text("Wall")
                        Picker("WallShade", selection: $wallShaderType) {
                            Text("Type1").tag(WallShaderType.type1)
                            Text("Type2").tag(WallShaderType.type2)
                            Text("Type3").tag(WallShaderType.type3)
                        }
                        .pickerStyle(.segmented)
                        .padding(5)
                        .foregroundStyle(.selection)

                        Button("Start", systemImage: "play") {
                            Task {

                            }
                        }
                    }
                    .frame(maxWidth: 350)
                }
                .padding(.vertical, 50)
                .padding(.horizontal, 10)
            }
            .frame(maxWidth: 350)
            .offset(z: 20)

            ZStack {
                Color.black.opacity(0.2)
                
                RealityView { content in
                    // Add content from the scene
                    if let immersiveContentEntity = try? await Entity(
                        named: "Visualizations",
                        in: realityKitContentBundle
                    ) {
                        content.add(immersiveContentEntity)
                    }
                    Task {
                        materials = await loadMaterials()
                    }
                } update: { content in
                    guard materials != nil else { return }
                    guard let root = content.entities.first!.children.first else {
                        assert(false, "No root entity found")
                        return
                    }

                    let material =
                        switch shaderType {
                        case .type1:
                            materials![0]
                        case .type2:
                            materials![1]
                        case .type3:
                            materials![2]
                        }
                    
                    let wallMaterial =
                    switch wallShaderType {
                        case .type1:
                        materials![3]
                    case .type2:
                        materials![4]
                    case .type3:
                        materials![5]
                    }

                    // Set the entity materials to the updated material
                    for entity in root.children {
                        let modelEntity = entity as? ModelEntity
                        if (entity.name.contains("Cube")){
                            modelEntity?.model?.materials = [material]
                        } else if (entity.name.contains("Wall")) {
                            modelEntity?.model?.materials = [wallMaterial]
                        }
                    }
                }
                .scaledToFit()
                .offset(z: -30)
                .frame(maxWidth: 650)
            }
        }
    }

    func loadMaterials() async -> [ShaderGraphMaterial]? {

        if (try? await Entity(
            named: "Visualizations",
            in: realityKitContentBundle
        )) != nil {
            //let root = visualizationEntity.children.first!
            let material1 = try? await ShaderGraphMaterial(
                named: "/Root/Material1",
                from: "Visualizations",
                in: realityKitContentBundle
            )
            let material2 = try? await ShaderGraphMaterial(
                named: "/Root/Material2",
                from: "Visualizations",
                in: realityKitContentBundle
            )
            let material3 = try? await ShaderGraphMaterial(
                named: "/Root/Material3",
                from: "Visualizations",
                in: realityKitContentBundle
            )
            let material4 = try? await ShaderGraphMaterial(
                named: "/Root/WallMaterial1",
                from: "Visualizations",
                in: realityKitContentBundle
            )
            let material5 = try? await ShaderGraphMaterial(
                named: "/Root/WallMaterial2",
                from: "Visualizations",
                in: realityKitContentBundle
            )
            let material6 = try? await ShaderGraphMaterial(
                named: "/Root/WallMaterial3",
                from: "Visualizations",
                in: realityKitContentBundle
            )
            
            assert(material1 != nil, "Failed to load material1")
            assert(material2 != nil, "Failed to load material2")
            assert(material3 != nil, "Failed to load material3")
            assert(material4 != nil, "Failed to load material1")
            assert(material5 != nil, "Failed to load material2")
            assert(material6 != nil, "Failed to load material3")

            return [material1!, material2!, material3!, material4!, material5!, material6!]
        } else {
            print("error loading scene")
        }

        return nil
    }
}

#Preview(windowStyle: .plain) {
    VisualizationsPreviewWrapper()
        .environment(AppModel())
}

private struct VisualizationsPreviewWrapper: View {
    var body: some View {
        VisualizationsMenuView()
    }
}
