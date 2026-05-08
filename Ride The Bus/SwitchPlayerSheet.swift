import SwiftUI

struct SwitchPlayerSheet: View {
    var players: [PlayerStat]
    var onSelect: (String) -> Void
    
    @State private var newName = ""
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Switch Player")
                .font(.largeTitle)
            
            ForEach(players) { player in
                Button(player.name) {
                    onSelect(player.name)
                    dismiss()
                }
                .buttonStyle(MainButtonStyle(color: .blue))
            }
            
            TextField("New player", text: $newName)
                .textFieldStyle(.roundedBorder)
            
            Button("Add Player") {
                let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmedName.isEmpty {
                    onSelect(trimmedName)
                    dismiss()
                }
            }
            .buttonStyle(MainButtonStyle(color: .green))
            
            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(MainButtonStyle(color: .gray))
        }
        .padding()
    }
}
