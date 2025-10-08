import SwiftUI

class ContentViewModel: ObservableObject {
    @Published var showTitle = true
}

struct ContentView: View {
    @ObservedObject var viewModel: ContentViewModel
    @State private var turn: Turn = .player

    @State private var diceNumbers: [Int] = [1, 1, 1]
    @State private var scales: [CGFloat] = [1.0, 1.0, 1.0]
    @State private var isRolling = false
    @State private var isRolled = false
    @State private var timer: Timer?

    @State private var opponentDiceNumbers: [Int] = [1, 1, 1]
    @State private var opponentScales: [CGFloat] = [1.0, 1.0, 1.0]
    @State private var opponentIsRolling = false
    @State private var opponentIsRolled = false

    @State private var resultText: String = ""

    var body: some View {
        if viewModel.showTitle{
            VStack {
                Text("チンチロリン").font(.largeTitle).padding()
                Button("ゲームスタート") {
                    viewModel.showTitle = false
                }
                .font(.title2)
                .padding()
            }
        } else {
            VStack {
                topDiceResultSection()

                Spacer()

                Group {
                    switch turn {
                    case .player:
                        PlayerView(
                            title: turn.title,
                            diceNumbers: diceNumbers,
                            scales: scales,
                            isRolling: isRolling,
                            isRolled: isRolled,
                            onRoll: rollDice,
                            isMyTurn: turn == .player,
                            yakuName: yakuName // 役名を渡す
                        )
                    case .opponent:
                        PlayerView(
                            title: turn.title,
                            diceNumbers: opponentDiceNumbers,
                            scales: opponentScales,
                            isRolling: opponentIsRolling,
                            isRolled: opponentIsRolled,
                            onRoll: {},
                            isMyTurn: false,
                            yakuName: yakuName // 役名を渡す
                        )
                    case .result:
                        ResultView(
                            myScore: calculateScore(diceNumbers: diceNumbers),
                            opponentScore: calculateScore(diceNumbers: opponentDiceNumbers),
                            resultText: resultText,
                            onReset: resetGame
                        )
                    }
                }

                Spacer()
                controlButton()
            }
            .padding()
            .onChange(of: turn) {
                if turn == .opponent {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            // まだ相手の番なら振る
                            if turn == .opponent {
                                rollOpponent()
                            }
                        }
                }
            }
        }
    }

    // MARK: - View Sections

    @ViewBuilder
    private func topDiceResultSection() -> some View {
        if turn == .opponent || turn == .result {
            VStack(spacing: 8) {
                Text("あなたの結果").font(.headline)
                DiceRowView(diceNumbers: diceNumbers, scales: scales)
                    .id(diceNumbers)
                Text(yakuName(diceNumbers: diceNumbers)) // 役名を追加

                if turn == .result {
                    Text("相手の結果").font(.headline)
                    DiceRowView(diceNumbers: opponentDiceNumbers, isOpponent: true)
                        .id(opponentDiceNumbers)
                    Text(yakuName(diceNumbers: opponentDiceNumbers)) // 役名を追加
                }
            }
            .padding(.top)
        } else {
            Spacer().frame(height: 130)
        }
    }
    @ViewBuilder
    private func controlButton() -> some View {
        if turn == .player && isRolled {
            Button("相手の番へ") { turn = .opponent }
                .font(.title2).padding()
        } else if turn == .opponent && opponentIsRolled {
            Button("結果へ") {
                let myScore = calculateScore(diceNumbers: diceNumbers)
                let opScore = calculateScore(diceNumbers: opponentDiceNumbers)
                resultText = myScore > opScore ? "あなたの勝ち！" :
                             myScore < opScore ? "あなたの負け！" : "引き分け"
                turn = .result
            }
            .font(.title2).padding()
        }
    }

    // MARK: - Game Logic

    private func rollDice() {
        guard !isRolling && !isRolled else { return }
        isRolling = true
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            diceNumbers = (0..<3).map { _ in Int.random(in: 1...6) }
        }
        withAnimation(.easeIn(duration: 0.2)) {
            scales = [1.3, 1.3, 1.3]
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            timer?.invalidate()
            timer = nil
            isRolling = false
            isRolled = true
            withAnimation(.easeOut(duration: 0.2)) {
                scales = [1.0, 1.0, 1.0]
            }
        }
    }

    private func rollOpponent() {
        guard !opponentIsRolling && !opponentIsRolled else { return }
        opponentIsRolling = true
        var opponentTimer: Timer?
        withAnimation(.easeIn(duration: 0.2)) {
            opponentScales = [1.3, 1.3, 1.3]
        }
        // 1秒間ランダムにサイコロを変化させる
        opponentTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            opponentDiceNumbers = (0..<3).map { _ in Int.random(in: 1...6) }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            opponentTimer?.invalidate()
            opponentTimer = nil
            opponentDiceNumbers = (0..<3).map { _ in Int.random(in: 1...6) }
            withAnimation(.easeOut(duration: 0.2)) {
                opponentScales = [1.0, 1.0, 1.0]
            }
            opponentIsRolling = false
            opponentIsRolled = true
        }
    }

    private func resetGame() {
        diceNumbers = [1, 1, 1]
        scales = [1.0, 1.0, 1.0]
        isRolling = false
        isRolled = false

        opponentDiceNumbers = [1, 1, 1]
        opponentScales = [1.0, 1.0, 1.0]
        opponentIsRolling = false
        opponentIsRolled = false

        resultText = ""
        turn = .player
    }

    private func calculateScore(diceNumbers: [Int]) -> Int {
        let sorted = diceNumbers.sorted()
        let set = Set(sorted)

        // ピンゾロ（1,1,1）
        if sorted == [1,1,1] { return 100 }
        // ゾロ目（2,2,2）～（6,6,6）
        if set.count == 1 { return 90 + sorted[0] }
        // シゴロ（4,5,6）
        if sorted == [4,5,6] { return 80 }
        // ヒフミ（1,2,3）
        if sorted == [1,2,3] { return 10 }
        // 役なし（3つとも異なる & 上記以外）
        if set.count == 3 { return 0 }
        // 通常役（2つ同じ＋1つ違う→その目がポイント）
        // 例: 2,2,5 → 5がポイント
        for i in 1...6 {
            if sorted.filter({ $0 == i }).count == 2 {
                let point = sorted.first(where: { $0 != i })!
                return point
            }
        }
        return 0
    }
    
    private func yakuName(diceNumbers: [Int]) -> String {
        let sorted = diceNumbers.sorted()
        let set = Set(sorted)
        if sorted == [1,1,1] { return "ピンゾロ" }
        if set.count == 1 { return "\(sorted[0])ゾロ" }
        if sorted == [4,5,6] { return "シゴロ" }
        if sorted == [1,2,3] { return "ヒフミ" }
        if set.count == 3 { return "役なし" }
        for i in 1...6 {
            if sorted.filter({ $0 == i }).count == 2 {
                let point = sorted.first(where: { $0 != i })!
                return "\(point)の目"
            }
        }
        return "役なし"
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(viewModel: ContentViewModel())
    }
}
