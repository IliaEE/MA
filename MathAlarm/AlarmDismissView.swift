import SwiftUI

struct AlarmDismissView: View {
    @EnvironmentObject var alarmManager: AlarmManager
    @EnvironmentObject var audioService: AudioService
    
    let alarm: Alarm
    @StateObject private var game: GameViewModel
    
    init(alarm: Alarm) {
        self.alarm = alarm
        _game = StateObject(wrappedValue: GameViewModel(difficulty: alarm.difficulty))
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.duoBg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Status bar
                GameStatusBar(
                    lives: game.lives,
                    currentRound: game.currentRound,
                    totalRounds: game.totalRounds,
                    difficulty: alarm.difficulty
                )
                .padding(.top, 8)
                
                // Timer bar — visible only during playing phase
                if game.gamePhase == .playing {
                    TimerProgressBar(
                        progress: game.roundTimerProgress,
                        timeString: game.roundTimeString,
                        colorHint: game.timerBarColor
                    )
                    .padding(.top, 12)
                    .transition(.opacity)
                }
                
                Spacer()
                
                // Main content based on game phase
                gameContent
                
                Spacer()
            }
        }
        .onAppear {
            audioService.startAlarm()
        }
        .onChange(of: game.gamePhase) { _, newPhase in
            if case .victory = newPhase {
                audioService.stopAlarm()
                audioService.playVictoryFeedback()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    alarmManager.dismissAlarm()
                }
            }
        }
        .onDisappear {
            audioService.stopAlarm()
            game.cleanup()
        }
    }
    
    // MARK: - Game Content Router
    
    @ViewBuilder
    private var gameContent: some View {
        switch game.gamePhase {
        case .playing:
            MatchPairsView(game: game)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            
        case .cooldown:
            CooldownOverlay(
                timeString: game.cooldownTimeString,
                livesLost: 3 - game.lives
            )
            .transition(.scale.combined(with: .opacity))
            
        case .roundComplete:
            RoundCompleteBanner(round: game.currentRound)
                .transition(.scale.combined(with: .opacity))
            
        case .victory:
            VictoryBanner()
                .transition(.scale.combined(with: .opacity))
        }
    }
}

// MARK: - Match Pairs View

struct MatchPairsView: View {
    @ObservedObject var game: GameViewModel
    @EnvironmentObject var audioService: AudioService
    
    @State private var shakeAmount: CGFloat = 0
    
    var body: some View {
        VStack(spacing: 20) {
            // Category tag
            CategoryTag(text: "MATCH PAIRS", color: .duoOrange)
            
            // Title
            VStack(spacing: 6) {
                Text("Round \(game.currentRound) of \(game.totalRounds)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(.duoText)
                
                Text("Match the expression with its answer")
                    .font(.system(size: 15))
                    .foregroundColor(.duoTextSecondary)
            }
            
            // Instruction
            Text("TAP A PAIR TO MATCH")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.duoTextSecondary)
                .tracking(1.5)
                .padding(.top, 8)
            
            // Pairs Grid
            pairsGrid
                .modifier(ShakeEffect(animatableData: shakeAmount))
        }
        .padding(20)
        .duoCard()
        .padding(.horizontal, 16)
        .onChange(of: game.lastMatchResult) { _, result in
            if result == .correct {
                audioService.playCorrectFeedback()
            } else if result == .incorrect {
                audioService.playIncorrectFeedback()
                withAnimation(.default) {
                    shakeAmount += 1
                }
            }
        }
    }
    
    // MARK: - Pairs Grid
    
    private var pairsGrid: some View {
        VStack(spacing: 10) {
            ForEach(Array(zip(game.shuffledExpressions.indices, game.shuffledExpressions)), id: \.1.id) { exprIndex, exprPair in
                let answerPair = exprIndex < game.shuffledAnswers.count ? game.shuffledAnswers[exprIndex] : nil
                
                HStack(spacing: 10) {
                    // Left tile (expression)
                    PairTile(
                        text: exprPair.expression,
                        style: expressionStyle(for: exprPair),
                        isDisabled: game.isMatched(exprPair)
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            game.selectExpression(exprPair)
                        }
                    }
                    
                    // Right tile (answer)
                    if let answer = answerPair {
                        PairTile(
                            text: answer.answer,
                            style: answerStyle(for: answer),
                            isDisabled: game.isMatched(answer)
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                game.selectAnswer(answer)
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Tile Styling
    
    private func expressionStyle(for pair: MathPair) -> PairTileStyle {
        if game.isMatched(pair) {
            return .matched
        }
        if game.showIncorrectAnimation && game.incorrectPairLeft == pair.id {
            return .incorrect
        }
        if game.showCorrectAnimation && game.selectedLeft?.id == pair.id {
            return .correct
        }
        if game.isExpressionSelected(pair) {
            return .selected
        }
        return .normal
    }
    
    private func answerStyle(for pair: MathPair) -> PairTileStyle {
        if game.isMatched(pair) {
            return .matched
        }
        if game.showIncorrectAnimation && game.incorrectPairRight == pair.id {
            return .incorrect
        }
        if game.showCorrectAnimation && game.selectedRight?.id == pair.id {
            return .correct
        }
        if game.isAnswerSelected(pair) {
            return .selected
        }
        return .normal
    }
}
