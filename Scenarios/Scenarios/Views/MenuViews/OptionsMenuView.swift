///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import SwiftUI

struct OptionsMenuView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismissWindow) var dismissWindow
    @State private var transparency: Double = 0.6
    @State private var brightness: Double = 0.5
    @State private var immersionLevel: Double = 0.8

    var body: some View {
        ZStack {

            Color.gray.opacity(0.8).ignoresSafeArea()
            
            RoundedRectangle(cornerRadius: 0)
                .fill(Color.black.opacity(0.6))
                .padding(0)
                .ignoresSafeArea()

            VStack(spacing: 30) {

                Text("Options")
                    .font(.system(size: 48, weight: .bold))
                    .shadow(color: .yellow.opacity(0.5), radius: 8, x: 0, y: 2)
                    .padding(.top, 30)
                    .gradientColor()
                
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading) {
                        Text("Menu Transparency")
                            .foregroundColor(.white)
                        Slider(value: $transparency, in: 0.2...1.0)
                    }

                    VStack(alignment: .leading) {
                        Text("Brightness")
                            .foregroundColor(.white)
                        Slider(value: $brightness, in: 0.0...1.0)
                    }

                    VStack(alignment: .leading) {
                        Text("Immersion Level")
                            .foregroundColor(.white)
                        Slider(value: $immersionLevel, in: 0.0...1.0)
                    }
                }
                .padding(.horizontal)
                .frame(maxWidth: 350)

        
                VStack(spacing: 20) {
                    
                    HStack(spacing: 20) {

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
            .padding()
        }
        .shadow(radius: 8)
    }
}

#Preview {
    OptionsMenuPreviewWrapper()
        .environment(AppModel())
}

private struct OptionsMenuPreviewWrapper: View {
    @State private var previewVisibility: Bool = true

    var body: some View {
        OptionsMenuView()
    }
}
