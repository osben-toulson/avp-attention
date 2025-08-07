///
/// Authors:
///     Osben Toulson
///     Alex Galvez-Vega
///

import SwiftUI

struct OptionsStartView: View {
    @State private var showNewMenu = false
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var selectedFrequency: Frequency = .medium

    enum Difficulty: String, CaseIterable, Identifiable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
        var id: String { rawValue }
    }

    enum Frequency: String, CaseIterable, Identifiable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            
            VStack(spacing: 20) {
//                Text("Options Start View")
//                    .font(.title)
                Button(action: {
                    showNewMenu = true
                }) {
                    Text("Open New Menu")
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }

         
            if showNewMenu {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()

                VStack(spacing: 16) {
                    Text("Options")
                        .font(.headline)
                    Divider()

                    HStack {
                        Text("Difficulty:")
                        Spacer()
                        Picker("", selection: $selectedDifficulty) {
                            ForEach(Difficulty.allCases) { difficulty in
                                Text(difficulty.rawValue).tag(difficulty)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }

                    HStack {
                        Text("Frequency:")
                        Spacer()
                        Picker("", selection: $selectedFrequency) {
                            ForEach(Frequency.allCases) { frequency in
                                Text(frequency.rawValue).tag(frequency)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }

                    Button("Close Menu") {
                        showNewMenu = false
                    }
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                }
                .padding()
                .frame(width: 350)
                .background(Color.black.opacity(0.7))
                .cornerRadius(12)
                .shadow(radius: 10)
                .transition(.scale)
            }
        }
        .animation(.easeInOut, value: showNewMenu)
    }
}

struct OptionsStartView_Previews: PreviewProvider {
    static var previews: some View {
        OptionsStartView()
    }
}
