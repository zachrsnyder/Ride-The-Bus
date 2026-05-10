import SwiftUI
import Combine

struct GameView: View {
    var playerName: String
    
    @Environment(\.dismiss) var dismiss
    
    @State private var currentPlayerName = ""
    @State private var players: [PlayerStat] = []
    @State private var deckMode: DeckMode = .standard
    @State private var inclusiveInside = false
    @State private var remainingDeck: [PlayingCard] = []
    @State private var drawnCards: [PlayingCard] = []
    @State private var currentStep = 1
    @State private var result: GameResult?
    @State private var runStart = Date()
    @State private var elapsedTime = 0.0
    @State private var showSwitchPlayer = false
    
    let timer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 18) {
            topBar
            settingsView
            statsView
            
            Spacer()
            
            Text(promptText)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            cardRow
            guessButtons
            
            Spacer()
        }
        .padding()
        .onAppear {
            if currentPlayerName.isEmpty {
                currentPlayerName = playerName
                addPlayerIfNeeded(playerName)
                resetDeck()
                startNewRun()
            }
        }
        .onReceive(timer) { _ in
            if result == nil {
                elapsedTime = Date().timeIntervalSince(runStart)
            }
        }
        .sheet(isPresented: $showSwitchPlayer) {
            SwitchPlayerSheet(players: players) { name in
                currentPlayerName = name
                addPlayerIfNeeded(name)
                startNewRun()
            }
        }
        .sheet(item: $result) { gameResult in
            GameResultView(
                result: gameResult,
                drawnCards: drawnCards,
                onRestart: { startNewRun() },
                onExit: { dismiss() }
            )
        }
    }
    
    var topBar: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Player: \(currentPlayerName)")
                Text("Time: \(formatTime(elapsedTime))")
            }
            
            Spacer()
            
            Button("Switch User") {
                showSwitchPlayer = true
            }
            .buttonStyle(.bordered)
            
            Button("End") {
                dismiss()
            }
            .buttonStyle(.bordered)
        }
    }
    
    var settingsView: some View {
        VStack(spacing: 10) {
            Picker("Deck", selection: $deckMode) {
                ForEach(DeckMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: deckMode) {
                resetDeck()
                startNewRun()
            }
            
            Toggle("Inclusive inside rule", isOn: $inclusiveInside)
                .onChange(of: inclusiveInside) {
                    startNewRun()
                }
        }
    }
    
    var statsView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Session Stats")
                .font(.headline)
            
            Text("Fastest: \(fastestText)")
            Text("Slowest: \(slowestText)")
            Text("Current Player: \(currentPlayerRecordText)")
            Text("Session Wins: \(totalWins)")
                .foregroundColor(.green)
            Text("Session Losses: \(totalLosses)")
                .foregroundColor(.red)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.12))
        .cornerRadius(10)
    }
    
    var cardRow: some View {
        GeometryReader { geometry in
            let cardWidth = min(90, (geometry.size.width - 36) / 4)
            
            HStack(spacing: 12) {
                ForEach(0..<4, id: \.self) { index in
                    if index < drawnCards.count {
                        CardView(card: drawnCards[index], width: cardWidth)
                    } else {
                        EmptyCardView(number: index + 1, width: cardWidth)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: 132)
    }
    
    var guessButtons: some View {
        VStack(spacing: 12) {
            if currentStep == 1 {
                HStack {
                    guessButton("Red", color: .red) { makeColorGuess(.red) }
                    guessButton("Black", color: .black) { makeColorGuess(.black) }
                }
            } else if currentStep == 2 {
                HStack {
                    guessButton("Higher", color: .blue) { makeHigherLowerGuess(higher: true) }
                    guessButton("Lower", color: .purple) { makeHigherLowerGuess(higher: false) }
                }
            } else if currentStep == 3 {
                HStack {
                    guessButton("Inside", color: .green) { makeInsideOutsideGuess(inside: true) }
                    guessButton("Outside", color: .orange) { makeInsideOutsideGuess(inside: false) }
                }
            } else {
                VStack(spacing: 10) {
                    HStack {
                        suitButton(.hearts)
                        suitButton(.diamonds)
                    }
                    HStack {
                        suitButton(.clubs)
                        suitButton(.spades)
                    }
                }
            }
        }
    }
    
    var promptText: String {
        switch currentStep {
        case 1: return "Guess the first card color"
        case 2: return "Will the next card be higher or lower?"
        case 3: return inclusiveInside ? "Is the next card inside or outside? Equal counts inside." : "Is the next card inside or outside? Equal loses."
        default: return "Guess the suit"
        }
    }
    
    var fastestText: String {
        guard let stat = allFinishedRuns().min(by: { $0.time < $1.time }) else {
            return "None yet"
        }
        return "\(stat.name) - \(formatTime(stat.time))"
    }
    
    var slowestText: String {
        guard let stat = allFinishedRuns().max(by: { $0.time < $1.time }) else {
            return "None yet"
        }
        return "\(stat.name) - \(formatTime(stat.time))"
    }
    
    var currentPlayerRecordText: String {
        guard let player = players.first(where: { $0.name == currentPlayerName }) else {
            return "0W - 0L"
        }
        
        return "\(player.wins)W - \(player.losses)L"
    }
    
    var totalWins: Int {
        players.reduce(0) { total, player in
            total + player.wins
        }
    }
    
    var totalLosses: Int {
        players.reduce(0) { total, player in
            total + player.losses
        }
    }
    
    func guessButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(title) {
            action()
        }
        .buttonStyle(MainButtonStyle(color: color))
    }
    
    func suitButton(_ suit: CardSuit) -> some View {
        Button {
            makeSuitGuess(suit)
        } label: {
            Label(suit.rawValue, systemImage: suit.iconName)
        }
        .buttonStyle(MainButtonStyle(color: suit.color == .red ? .red : .black))
    }
    
    func startNewRun() {
        drawnCards = []
        currentStep = 1
        result = nil
        runStart = Date()
        elapsedTime = 0
        
        if deckMode == .standard && remainingDeck.count < 4 {
            resetDeck()
        }
    }
    
    func makeColorGuess(_ guess: CardColor) {
        let card = drawCard()
        drawnCards.append(card)
        
        if card.suit.color == guess {
            currentStep = 2
        } else {
            finishRun(didWin: false, message: "Wrong color. \(card.title) was \(card.suit.color.rawValue.lowercased()).")
        }
    }
    
    func makeHigherLowerGuess(higher: Bool) {
        let card = drawCard()
        drawnCards.append(card)
        
        guard let firstCard = drawnCards.first else { return }
        
        if card.rank.rawValue == firstCard.rank.rawValue {
            finishRun(didWin: false, message: "Equal cards lose on the second guess.")
        } else if higher == (card.rank.rawValue > firstCard.rank.rawValue) {
            currentStep = 3
        } else {
            finishRun(didWin: false, message: "Wrong guess. \(card.title) was not \(higher ? "higher" : "lower").")
        }
    }
    
    func makeInsideOutsideGuess(inside: Bool) {
        let card = drawCard()
        drawnCards.append(card)
        
        let firstValue = drawnCards[0].rank.rawValue
        let secondValue = drawnCards[1].rank.rawValue
        let lowValue = min(firstValue, secondValue)
        let highValue = max(firstValue, secondValue)
        let cardValue = card.rank.rawValue
        let isEqual = cardValue == lowValue || cardValue == highValue
        let isInside = inclusiveInside ? (cardValue >= lowValue && cardValue <= highValue) : (cardValue > lowValue && cardValue < highValue)
        
        if isEqual && !inclusiveInside {
            finishRun(didWin: false, message: "Equal cards lose with the exclusive rule.")
        } else if inside == isInside {
            currentStep = 4
        } else {
            finishRun(didWin: false, message: "Wrong guess on inside or outside.")
        }
    }
    
    func makeSuitGuess(_ guess: CardSuit) {
        let card = drawCard()
        drawnCards.append(card)
        
        if card.suit == guess {
            finishRun(didWin: true, message: "\(currentPlayerName) rode the bus successfully.")
        } else {
            finishRun(didWin: false, message: "Wrong suit. The card was \(card.suit.rawValue).")
        }
    }
    
    func drawCard() -> PlayingCard {
        if deckMode == .endless {
            return allCards().randomElement()!
        }
        
        if remainingDeck.isEmpty {
            resetDeck()
        }
        
        return remainingDeck.removeFirst()
    }
    
    func resetDeck() {
        remainingDeck = allCards().shuffled()
    }
    
    func allCards() -> [PlayingCard] {
        var cards: [PlayingCard] = []
        
        for suit in CardSuit.allCases {
            for rank in CardRank.allCases {
                cards.append(PlayingCard(rank: rank, suit: suit))
            }
        }
        
        return cards
    }
    
    func finishRun(didWin: Bool, message: String) {
        let finalTime = Date().timeIntervalSince(runStart)
        elapsedTime = finalTime
        recordResult(time: finalTime, didWin: didWin)
        result = GameResult(
            didWin: didWin,
            playerName: currentPlayerName,
            message: message,
            time: finalTime
        )
    }
    
    func addPlayerIfNeeded(_ name: String) {
        if !players.contains(where: { $0.name == name }) {
            players.append(PlayerStat(name: name))
        }
    }
    
    func recordResult(time: Double, didWin: Bool) {
        addPlayerIfNeeded(currentPlayerName)
        guard let index = players.firstIndex(where: { $0.name == currentPlayerName }) else {
            return
        }
        
        players[index].times.append(time)
        
        if didWin {
            players[index].wins += 1
        } else {
            players[index].losses += 1
        }
    }
    
    func allFinishedRuns() -> [(name: String, time: Double)] {
        players.flatMap { player in
            player.times.map { (name: player.name, time: $0) }
        }
    }
    
    func formatTime(_ time: Double) -> String {
        String(format: "%.1fs", time)
    }
}

struct CardView: View {
    var card: PlayingCard
    var width: CGFloat = 90
    
    var body: some View {
        VStack(spacing: 10) {
            Text(card.rank.label)
                .font(.title)
                .fontWeight(.bold)
            
            Image(systemName: card.suit.iconName)
                .font(.title)
            
            Text(card.suit.rawValue)
                .font(.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(width: width, height: width * 1.42)
        .background(Color.white)
        .foregroundColor(card.suit.color == .red ? .red : .black)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray, lineWidth: 2)
        )
        .cornerRadius(10)
    }
}

struct EmptyCardView: View {
    var number: Int
    var width: CGFloat = 90
    
    var body: some View {
        VStack {
            Text("\(number)")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Card")
                .font(.caption)
        }
        .frame(width: width, height: width * 1.42)
        .foregroundColor(.gray)
        .background(Color.gray.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.5), lineWidth: 2)
        )
        .cornerRadius(10)
    }
}
