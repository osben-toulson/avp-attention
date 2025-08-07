///
/// Authors:
///     Osben Toulson
///


import SwiftUI

struct GradientColor: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(
                LinearGradient(colors: [Color.yellow, Color.orange],
                               startPoint: .leading,
                               endPoint: .trailing)
            )
    }
}

extension View {
    func gradientColor() -> some View {
        modifier(GradientColor())
    }
}
