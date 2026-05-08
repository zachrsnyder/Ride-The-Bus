import SwiftUI

struct MainButtonStyle: ButtonStyle {
    var color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .frame(maxWidth: .infinity)
            .background(color.opacity(configuration.isPressed ? 0.75 : 1.0))
            .foregroundColor(.white)
            .cornerRadius(10)
    }
}
