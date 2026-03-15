import SwiftUI

// MARK: - Brand Color Palette
extension Color {
    // Primary Brand — #BB75E6
    static let duoGreen = Color(hex: "BB75E6")
    static let duoGreenDark = Color(hex: "9B52CF")
    static let duoGreenLight = Color(hex: "EDD9FA")
    
    // Accent
    static let duoBlue = Color(hex: "1CB0F6")
    static let duoBlueDark = Color(hex: "1899D6")
    static let duoBlueLight = Color(hex: "DDF4FF")
    
    // Red / Hearts
    static let duoRed = Color(hex: "FF4B4B")
    static let duoRedDark = Color(hex: "EA2B2B")
    static let duoRedLight = Color(hex: "FFE0E0")
    
    // Orange
    static let duoOrange = Color(hex: "FF9600")
    static let duoOrangeLight = Color(hex: "FFF0D5")
    
    // Yellow
    static let duoYellow = Color(hex: "FFC800")
    
    // Purple
    static let duoPurple = Color(hex: "CE82FF")
    static let duoPurpleLight = Color(hex: "F3E5FF")
    // Easy level green (separate from brand)
    static let duoEasyGreen = Color(hex: "58CC02")
    static let duoEasyGreenDark = Color(hex: "46A302")
    static let duoEasyGreenLight = Color(hex: "D7FFB8")
    
    // Neutrals
    static let duoGray = Color(hex: "AFAFAF")
    static let duoGrayLight = Color(hex: "E5E5E5")
    static let duoGrayLighter = Color(hex: "F7F7F7")
    static let duoText = Color(hex: "3C3C3C")
    static let duoTextSecondary = Color(hex: "777777")
    static let duoCardBg = Color(hex: "FFFFFF")
    static let duoBg = Color(hex: "F7F7F7")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Custom Button Styles

struct DuoGreenButtonStyle: ButtonStyle {
    var isDisabled: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isDisabled ? Color.duoGray : Color.duoGreenDark)
                        .offset(y: 4)
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isDisabled ? Color.duoGrayLight : Color.duoGreen)
                        .offset(y: configuration.isPressed ? 4 : 0)
                }
            )
            .offset(y: configuration.isPressed ? 4 : 0)
    }
}

struct DuoOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundColor(.duoText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.duoGrayLight)
                        .offset(y: 4)
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .offset(y: configuration.isPressed ? 4 : 0)
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.duoGrayLight, lineWidth: 2)
                        .offset(y: configuration.isPressed ? 4 : 0)
                }
            )
            .offset(y: configuration.isPressed ? 4 : 0)
    }
}

// MARK: - Card Modifier

struct DuoCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.duoCardBg)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
            )
    }
}

extension View {
    func duoCard() -> some View {
        modifier(DuoCardModifier())
    }
}

// MARK: - Match Pair Tile Style

struct PairTileStyle {
    let backgroundColor: Color
    let borderColor: Color
    let borderWidth: CGFloat
    let textColor: Color
    
    static let normal = PairTileStyle(
        backgroundColor: .white,
        borderColor: Color.duoGrayLight,
        borderWidth: 2,
        textColor: .duoText
    )
    
    static let selected = PairTileStyle(
        backgroundColor: Color.duoBlueLight,
        borderColor: Color.duoBlue,
        borderWidth: 2.5,
        textColor: .duoText
    )
    
    static let correct = PairTileStyle(
        backgroundColor: Color.duoEasyGreenLight,
        borderColor: Color.duoEasyGreen,
        borderWidth: 2.5,
        textColor: .duoEasyGreenDark
    )
    
    static let incorrect = PairTileStyle(
        backgroundColor: Color.duoRedLight,
        borderColor: Color.duoRed,
        borderWidth: 2.5,
        textColor: .duoRedDark
    )
    
    static let matched = PairTileStyle(
        backgroundColor: Color.duoEasyGreenLight.opacity(0.5),
        borderColor: Color.duoEasyGreen.opacity(0.3),
        borderWidth: 2,
        textColor: .duoEasyGreenDark.opacity(0.5)
    )
}
