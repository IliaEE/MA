import Foundation
import Combine
import SwiftUI

class GameViewModel: ObservableObject {
    // MARK: - Published State
    @Published var currentPairs: [MathPair] = []
    @Published var shuffledExpressions: [MathPair] = []
    @Published var shuffledAnswers: [MathPair] = []
    
    @Published var selectedLeft: MathPair?
    @Published var selectedRight: MathPair?
    
    @Published var matchedPairIDs: Set<UUID> = []
    @Published var lastMatchResult: MatchResult = .pending
    
    @Published var lives: Int = 3
    @Published var currentRound: Int = 1
    @Published var totalRounds: Int = 3
    
    @Published var gamePhase: GamePhase = .playing
    @Published var cooldownRemaining: Int = 0
    
    @Published var showCorrectAnimation: Bool = false
    @Published var showIncorrectAnimation: Bool = false
    @Published var incorrectPairLeft: UUID?
    @Published var incorrectPairRight: UUID?
    
    @Published var completedRounds: [Bool] = []
    
    // MARK: - Round Timer
    @Published var roundTimeRemaining: TimeInterval = 0
    @Published var roundTimerProgress: CGFloat = 1.0  // 1.0 = full, 0.0 = empty
    private var roundTotalDuration: TimeInterval = 120
    private var roundTimer: Timer?
    
    // MARK: - Config
    let difficulty: Difficulty
    private var livesLost: Int = 0
    private var cooldownTimer: Timer?
    private var consecutiveCorrectRounds: Int = 0
    
    // MARK: - Init
    
    init(difficulty: Difficulty) {
        self.difficulty = difficulty
        generateNewRound()
    }
    
    // MARK: - Round Generation
    
    func generateNewRound() {
        let pairs = MathProblemGenerator.generatePairs(
            count: difficulty.pairsCount,
            difficulty: difficulty
        )
        currentPairs = pairs
        shuffledExpressions = pairs.shuffled()
        shuffledAnswers = pairs.shuffled()
        matchedPairIDs = []
        selectedLeft = nil
        selectedRight = nil
        lastMatchResult = .pending
        showCorrectAnimation = false
        showIncorrectAnimation = false
        incorrectPairLeft = nil
        incorrectPairRight = nil
        gamePhase = .playing
        
        // Start round timer
        startRoundTimer()
    }
    
    // MARK: - Round Timer
    
    private func startRoundTimer() {
        roundTimer?.invalidate()
        
        roundTotalDuration = difficulty.roundDuration(forRound: currentRound)
        roundTimeRemaining = roundTotalDuration
        roundTimerProgress = 1.0
        
        roundTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            DispatchQueue.main.async {
                guard self.gamePhase == .playing else { return }
                
                self.roundTimeRemaining -= 0.05
                self.roundTimerProgress = max(0, self.roundTimeRemaining / self.roundTotalDuration)
                
                if self.roundTimeRemaining <= 0 {
                    self.handleTimerExpired()
                }
            }
        }
    }
    
    private func stopRoundTimer() {
        roundTimer?.invalidate()
        roundTimer = nil
    }
    
    private func handleTimerExpired() {
        stopRoundTimer()
        
        lives -= 1
        livesLost += 1
        
        if lives <= 0 {
            startCooldown()
        } else {
            // Restart the same round with fresh pairs
            generateNewRound()
        }
    }
    
    var roundTimeString: String {
        let total = Int(ceil(roundTimeRemaining))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    /// Progress bar color: green → yellow → red as time decreases
    var timerBarColor: String {
        if roundTimerProgress > 0.5 {
            return "green"
        } else if roundTimerProgress > 0.2 {
            return "yellow"
        } else {
            return "red"
        }
    }
    
    // MARK: - Selection Logic
    
    func selectExpression(_ pair: MathPair) {
        guard gamePhase == .playing else { return }
        guard !matchedPairIDs.contains(pair.id) else { return }
        
        withAnimation(.easeInOut(duration: 0.2)) {
            if selectedLeft?.id == pair.id {
                selectedLeft = nil
            } else {
                selectedLeft = pair
            }
        }
        
        checkMatch()
    }
    
    func selectAnswer(_ pair: MathPair) {
        guard gamePhase == .playing else { return }
        guard !matchedPairIDs.contains(pair.id) else { return }
        
        withAnimation(.easeInOut(duration: 0.2)) {
            if selectedRight?.id == pair.id {
                selectedRight = nil
            } else {
                selectedRight = pair
            }
        }
        
        checkMatch()
    }
    
    // MARK: - Match Checking
    
    private func checkMatch() {
        guard let left = selectedLeft, let right = selectedRight else { return }
        
        if left.id == right.id {
            // Correct match!
            handleCorrectMatch(left)
        } else {
            // Wrong match
            handleIncorrectMatch(left: left, right: right)
        }
    }
    
    private func handleCorrectMatch(_ pair: MathPair) {
        lastMatchResult = .correct
        showCorrectAnimation = true
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            matchedPairIDs.insert(pair.id)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self = self else { return }
            self.selectedLeft = nil
            self.selectedRight = nil
            self.showCorrectAnimation = false
            
            // Check if all pairs matched
            if self.matchedPairIDs.count == self.currentPairs.count {
                self.handleRoundComplete()
            }
        }
    }
    
    private func handleIncorrectMatch(left: MathPair, right: MathPair) {
        lastMatchResult = .incorrect
        showIncorrectAnimation = true
        incorrectPairLeft = left.id
        incorrectPairRight = right.id
        
        lives -= 1
        livesLost += 1
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self = self else { return }
            self.selectedLeft = nil
            self.selectedRight = nil
            self.showIncorrectAnimation = false
            self.incorrectPairLeft = nil
            self.incorrectPairRight = nil
            self.lastMatchResult = .pending
            
            if self.lives <= 0 {
                self.startCooldown()
            }
        }
    }
    
    // MARK: - Round Complete
    
    private func handleRoundComplete() {
        stopRoundTimer()
        completedRounds.append(true)
        consecutiveCorrectRounds += 1
        
        if currentRound >= totalRounds {
            // Victory!
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                gamePhase = .victory
            }
        } else {
            gamePhase = .roundComplete
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                guard let self = self else { return }
                self.currentRound += 1
                self.generateNewRound()
            }
        }
    }
    
    // MARK: - Cooldown System
    
    private func startCooldown() {
        stopRoundTimer()
        
        let cooldownDuration: Int
        switch livesLost {
        case 1:
            cooldownDuration = 60   // 1 minute
        case 2:
            cooldownDuration = 120  // 2 minutes
        default:
            cooldownDuration = 300  // 5 minutes
        }
        
        cooldownRemaining = cooldownDuration
        gamePhase = .cooldown(seconds: cooldownDuration)
        
        cooldownTimer?.invalidate()
        cooldownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            DispatchQueue.main.async {
                self.cooldownRemaining -= 1
                self.gamePhase = .cooldown(seconds: self.cooldownRemaining)
                
                if self.cooldownRemaining <= 0 {
                    timer.invalidate()
                    self.endCooldown()
                }
            }
        }
    }
    
    private func endCooldown() {
        cooldownTimer?.invalidate()
        cooldownTimer = nil
        
        // Restore 1 life
        lives = 1
        gamePhase = .playing
    }
    
    // MARK: - Helpers
    
    var progressDots: [DotState] {
        var dots: [DotState] = []
        for i in 0..<currentPairs.count {
            let pair = currentPairs[i]
            if matchedPairIDs.contains(pair.id) {
                dots.append(.matched)
            } else {
                dots.append(.pending)
            }
        }
        return dots
    }
    
    var cooldownTimeString: String {
        let minutes = cooldownRemaining / 60
        let seconds = cooldownRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func isExpressionSelected(_ pair: MathPair) -> Bool {
        selectedLeft?.id == pair.id
    }
    
    func isAnswerSelected(_ pair: MathPair) -> Bool {
        selectedRight?.id == pair.id
    }
    
    func isMatched(_ pair: MathPair) -> Bool {
        matchedPairIDs.contains(pair.id)
    }
    
    func cleanup() {
        cooldownTimer?.invalidate()
        cooldownTimer = nil
        roundTimer?.invalidate()
        roundTimer = nil
    }
    
    deinit {
        cleanup()
    }
}

enum DotState {
    case matched
    case pending
}
