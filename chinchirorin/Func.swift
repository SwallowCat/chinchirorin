import Foundation

func rollDice() -> [Int] {
    return (0..<3).map { _ in Int.random(in: 1...6) }
}

// 点数計算関数
func calculateScore(diceNumbers: [Int]) -> Int {
    if diceNumbers.allSatisfy({ $0 == 1 }) {
        return 5
    } else if diceNumbers.allSatisfy({ $0 == diceNumbers.first }) {
        return 3
    } else {
        return 0
    }
}
