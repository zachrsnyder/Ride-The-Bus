import SwiftUI

struct StartScreen: View {
    @State private var showNameSheet = false
    @State private var playerName = ""
    @State private var startGame = false
    @State private var showGameInfo = false
    @State private var showDevInfo = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {
                Spacer()
                
                Text("Ride The Bus")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Button("Start Game") {
                    showNameSheet = true
                }
                .buttonStyle(MainButtonStyle(color: .red))
                
                Button("Game Info") {
                    showGameInfo = true
                }
                .buttonStyle(MainButtonStyle(color: .green))
                
                Button("Developer Info") {
                    showDevInfo = true
                }
                .buttonStyle(MainButtonStyle(color: .orange))
                
                Spacer()
            }
            .padding()
            .navigationDestination(isPresented: $startGame) {
                GameView(playerName: playerName)
            }
            .sheet(isPresented: $showNameSheet) {
                NameInput_Sheet(playerName: $playerName, startGame: $startGame)
            }
            .sheet(isPresented: $showGameInfo) {
                InfoSheet(
                    title: "Game Info",
                    message: "Guess red or black, higher or lower, inside or outside, then the suit. One wrong guess ends the run."
                )
            }
            .sheet(isPresented: $showDevInfo) {
                InfoSheet(
                    title: "Developer Info",
                    message: "Created by Zach Snyder for the final iOS App Dev Assignment."
                )
            }
        }
    }
}
