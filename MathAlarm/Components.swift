import SwiftUI

// MARK: - Custom Heart Icon (uses heart.svg from assets)

struct HeartIcon: View {
    let filled: Bool
    var size: CGFloat = 22
    
    var body: some View {
        Image("heart")
            .renderingMode(.template)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .foregroundColor(filled ? .duoRed : .duoGrayLight)
            .opacity(filled ? 1.0 : 0.5)
    }
}

// MARK: - Timer Progress Bar

struct TimerProgressBar: View {
    let progress: CGFloat  // 1.0 = full, 0.0 = empty
    let timeString: String
    let colorHint: String  // "green", "yellow", "red"
    
    private var barColor: Color {
        switch colorHint {
        case "green": return .duoEasyGreen
        case "yellow": return .duoYellow
        default: return .duoRed
        }
    }
    
    private var barBackground: Color {
        switch colorHint {
        case "green": return .duoEasyGreenLight
        case "yellow": return Color.duoYellow.opacity(0.2)
        default: return .duoRedLight
        }
    }
    
    var body: some View {
        VStack(spacing: 6) {
            // Time label
            HStack {
                Image(systemName: "clock.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(barColor)
                
                Text(timeString)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(barColor)
                
                Spacer()
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 6)
                        .fill(barBackground)
                        .frame(height: 10)
                    
                    // Filled portion
                    RoundedRectangle(cornerRadius: 6)
                        .fill(barColor)
                        .frame(width: max(0, geo.size.width * progress), height: 10)
                        .animation(.linear(duration: 0.05), value: progress)
                }
            }
            .frame(height: 10)
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Status Bar (Lives, Round, Progress)

struct GameStatusBar: View {
    let lives: Int
    let currentRound: Int
    let totalRounds: Int
    let difficulty: Difficulty
    
    var body: some View {
        HStack(spacing: 0) {
            // Round indicator
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .foregroundColor(.duoYellow)
                    .font(.system(size: 14))
                Text("\(currentRound)/\(totalRounds)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.duoText)
            }
            .frame(maxWidth: .infinity)
            
            // Difficulty
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(.duoBlue)
                    .font(.system(size: 14))
                Text(difficulty.rawValue)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.duoText)
            }
            .frame(maxWidth: .infinity)
            
            // Lives — custom heart SVG
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    HeartIcon(filled: index < lives, size: 20)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        )
        .padding(.horizontal, 16)
    }
}

// MARK: - Pair Tile

struct PairTile: View {
    let text: String
    let style: PairTileStyle
    let isDisabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(style.textColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .padding(.horizontal, 8)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(style.borderColor.opacity(0.3))
                            .offset(y: 3)
                        RoundedRectangle(cornerRadius: 14)
                            .fill(style.backgroundColor)
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(style.borderColor, lineWidth: style.borderWidth)
                    }
                )
        }
        .disabled(isDisabled)
        .scaleEffect(isDisabled && style.backgroundColor == Color.duoEasyGreenLight.opacity(0.5) ? 0.95 : 1.0)
        .opacity(isDisabled && style.backgroundColor == Color.duoEasyGreenLight.opacity(0.5) ? 0.6 : 1.0)
    }
}

// MARK: - Progress Dots

struct ProgressDots: View {
    let dots: [DotState]
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<dots.count, id: \.self) { index in
                Circle()
                    .fill(dots[index] == .matched ? Color.duoEasyGreen : Color.duoGrayLight)
                    .frame(width: 10, height: 10)
                    .animation(.spring(response: 0.3), value: dots[index])
            }
        }
    }
}

// MARK: - Round Complete Banner

struct RoundCompleteBanner: View {
    let round: Int
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.duoEasyGreen)
            
            Text("Round \(round) Complete!")
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.duoText)
            
            Text("Get ready for the next round...")
                .font(.system(size: 16))
                .foregroundColor(.duoTextSecondary)
        }
        .transition(.scale.combined(with: .opacity))
    }
}

// MARK: - Victory View

struct VictoryBanner: View {
    @State private var showConfetti = false
    @State private var scale: CGFloat = 0.5
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                // Celebration circles
                ForEach(0..<8, id: \.self) { i in
                    Circle()
                        .fill(celebrationColor(for: i))
                        .frame(width: 16, height: 16)
                        .offset(
                            x: showConfetti ? CGFloat.random(in: -120...120) : 0,
                            y: showConfetti ? CGFloat.random(in: -120...120) : 0
                        )
                        .opacity(showConfetti ? 0 : 1)
                        .animation(
                            .easeOut(duration: 1.5).delay(Double(i) * 0.05),
                            value: showConfetti
                        )
                }
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.duoYellow)
                    .scaleEffect(scale)
            }
            
            Text("Alarm Dismissed! 🎉")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.duoText)
            
            Text("Great math skills! Have a wonderful day.")
                .font(.system(size: 16))
                .foregroundColor(.duoTextSecondary)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) {
                scale = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showConfetti = true
            }
        }
    }
    
    private func celebrationColor(for index: Int) -> Color {
        let colors: [Color] = [.duoGreen, .duoBlue, .duoYellow, .duoOrange, .duoPurple, .duoRed]
        return colors[index % colors.count]
    }
}

// MARK: - Cooldown View

struct CooldownOverlay: View {
    let timeString: String
    let livesLost: Int
    
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 24) {
            // Pulsing alarm icon
            ZStack {
                Circle()
                    .fill(Color.duoRed.opacity(0.15))
                    .frame(width: 140, height: 140)
                    .scaleEffect(pulseScale)
                
                Circle()
                    .fill(Color.duoRed.opacity(0.1))
                    .frame(width: 110, height: 110)
                
                Image(systemName: "alarm.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.duoRed)
            }
            
            Text("Out of Lives!")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.duoText)
            
            Text("Wait for lives to restore")
                .font(.system(size: 16))
                .foregroundColor(.duoTextSecondary)
            
            // Countdown
            Text(timeString)
                .font(.system(size: 56, weight: .bold, design: .monospaced))
                .foregroundColor(.duoRed)
                .padding(.vertical, 8)
            
            // Hearts recovering — custom SVG
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { index in
                    HeartIcon(filled: index < (3 - livesLost), size: 32)
                }
            }
            
            Text("The alarm will keep ringing")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.duoTextSecondary)
                .padding(.top, 8)
        }
        .padding(32)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulseScale = 1.15
            }
        }
    }
}

// MARK: - Tag Badge (like "MATCH PAIRS" in Duolingo)

struct CategoryTag: View {
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "link")
                .font(.system(size: 11, weight: .bold))
            Text(text)
                .font(.system(size: 12, weight: .bold))
        }
        .foregroundColor(color)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(color.opacity(0.12))
        )
    }
}

// MARK: - Shake Effect

struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 10
    var shakesPerUnit = 3
    var animatableData: CGFloat
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(
                translationX: amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)),
                y: 0
            )
        )
    }
}
