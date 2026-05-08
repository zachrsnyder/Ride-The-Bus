import SwiftUI

struct NameInput_Sheet: View {
    @Binding var playerName: String
    @Binding var startGame: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 25) {
            Text("Enter Your Name")
                .font(.title)
            
            TextField("Name", text: $playerName)
                .textFieldStyle(.roundedBorder)
                .padding()
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(MainButtonStyle(color: .gray))
                
                Button("Start") {
                    let trimmedName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmedName.isEmpty {
                        playerName = trimmedName
                        dismiss()
                        startGame = true
                    }
                }
                .buttonStyle(MainButtonStyle(color: .blue))
            }
        }
        .padding()
    }
}
