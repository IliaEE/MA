import Foundation

struct MathPair: Identifiable, Equatable {
    let id = UUID()
    let expression: String
    let answer: String
    let answerValue: Int
}

enum MathOperation: CaseIterable {
    case addition
    case subtraction
    case multiplication
    case percentage
    
    var symbol: String {
        switch self {
        case .addition: return "+"
        case .subtraction: return "−"
        case .multiplication: return "×"
        case .percentage: return "%"
        }
    }
}

struct MathProblemGenerator {
    
    static func generatePairs(count: Int, difficulty: Difficulty) -> [MathPair] {
        var pairs: [MathPair] = []
        var usedAnswers: Set<Int> = []
        
        while pairs.count < count {
            let operations = MathOperation.allCases
            let operation = operations.randomElement()!
            
            if let pair = generatePair(operation: operation, difficulty: difficulty, excluding: usedAnswers) {
                usedAnswers.insert(pair.answerValue)
                pairs.append(pair)
            }
        }
        
        return pairs
    }
    
    private static func generatePair(
        operation: MathOperation,
        difficulty: Difficulty,
        excluding usedAnswers: Set<Int>
    ) -> MathPair? {
        let range = difficulty.numberRange
        
        for _ in 0..<50 {
            var a: Int
            var b: Int
            var result: Int
            var expression: String
            
            switch operation {
            case .addition:
                a = Int.random(in: range)
                b = Int.random(in: range)
                result = a + b
                expression = "\(a) + \(b)"
                
            case .subtraction:
                a = Int.random(in: range)
                b = Int.random(in: 1...a)
                result = a - b
                expression = "\(a) − \(b)"
                
            case .multiplication:
                let mulRange: ClosedRange<Int>
                switch difficulty {
                case .easy: mulRange = 1...5
                case .medium: mulRange = 2...9
                case .hard: mulRange = 3...12
                }
                a = Int.random(in: mulRange)
                b = Int.random(in: mulRange)
                result = a * b
                expression = "\(a) × \(b)"
                
            case .percentage:
                let percentages = [10, 20, 25, 50, 75]
                let pct = percentages.randomElement()!
                let bases: [Int]
                switch difficulty {
                case .easy: bases = [10, 20, 40, 50, 100]
                case .medium: bases = [20, 40, 60, 80, 100, 200]
                case .hard: bases = [50, 80, 120, 150, 200, 300, 400]
                }
                let base = bases.randomElement()!
                result = base * pct / 100
                expression = "\(pct)% of \(base)"
            }
            
            if result >= 0 && !usedAnswers.contains(result) {
                return MathPair(expression: expression, answer: "\(result)", answerValue: result)
            }
        }
        
        return nil
    }
}
