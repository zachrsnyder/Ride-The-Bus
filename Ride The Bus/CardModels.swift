import SwiftUI

enum DeckMode: String, CaseIterable {
    case endless = "Endless"
    case standard = "Standard"
}

enum CardColor: String, CaseIterable {
    case red = "Red"
    case black = "Black"
}

enum CardSuit: String, CaseIterable {
    case hearts = "Hearts"
    case diamonds = "Diamonds"
    case clubs = "Clubs"
    case spades = "Spades"
    
    var color: CardColor {
        self == .hearts || self == .diamonds ? .red : .black
    }
    
    var iconName: String {
        switch self {
        case .hearts: return "suit.heart.fill"
        case .diamonds: return "suit.diamond.fill"
        case .clubs: return "suit.club.fill"
        case .spades: return "suit.spade.fill"
        }
    }
}

enum CardRank: Int, CaseIterable {
    case ace = 1
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9
    case ten = 10
    case jack = 11
    case queen = 12
    case king = 13
    
    var label: String {
        switch self {
        case .ace: return "A"
        case .jack: return "J"
        case .queen: return "Q"
        case .king: return "K"
        default: return "\(rawValue)"
        }
    }
}

struct PlayingCard: Identifiable, Equatable {
    let rank: CardRank
    let suit: CardSuit
    
    var id: String {
        "\(rank.rawValue)-\(suit.rawValue)"
    }
    
    var title: String {
        "\(rank.label) of \(suit.rawValue)"
    }
}

struct PlayerStat: Identifiable {
    let id = UUID()
    var name: String
    var times: [Double] = []
    var wins: Int = 0
    var losses: Int = 0
    
    var fastest: Double? {
        times.min()
    }
    
    var slowest: Double? {
        times.max()
    }
}

struct GameResult: Identifiable {
    let id = UUID()
    let didWin: Bool
    let playerName: String
    let message: String
    let time: Double
}
