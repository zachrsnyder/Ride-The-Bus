import SwiftUI

struct GameResultView: View {
    var result: GameResult
    var drawnCards: [PlayingCard]
    var onRestart: () -> Void
    var onExit: () -> Void
    
    var body: some View {
        VStack(spacing: 22) {
            Text(result.didWin ? "You Made It!" : "Game Over")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(result.message)
                .multilineTextAlignment(.center)
            
            Text("Time: \(formatTime(result.time))")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 6) {
                ForEach(drawnCards) { card in
                    Text(card.title)
                }
            }
            
            Button("Play Again") {
                onRestart()
            }
            .buttonStyle(MainButtonStyle(color: .blue))
            
            Button("Back to Menu") {
                onExit()
            }
            .buttonStyle(MainButtonStyle(color: .gray))
        }
        .padding()
    }
    
    func formatTime(_ time: Double) -> String {
        String(format: "%.1f seconds", time)
    }
}
