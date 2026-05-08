import SwiftUI

struct InfoSheet: View {
    var title: String
    var message: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
            
            Button("Close") {
                dismiss()
            }
            .buttonStyle(MainButtonStyle(color: .blue))
        }
        .padding()
    }
}
