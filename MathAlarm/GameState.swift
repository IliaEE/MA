import Foundation

enum GamePhase: Equatable {
    case playing
    case cooldown(seconds: Int)
    case roundComplete
    case victory
}

enum SelectionSide: Equatable {
    case left
    case right
}

struct Selection: Equatable {
    let pairID: UUID
    let side: SelectionSide
}

enum MatchResult: Equatable {
    case correct
    case incorrect
    case pending
}
