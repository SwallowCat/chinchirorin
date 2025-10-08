// chinchirorin/PlayerView.swift

import SwiftUI

struct PlayerView: View {
    let title: String
    let diceNumbers: [Int]
    let scales: [CGFloat]
    let isRolling: Bool
    let isRolled: Bool
    let onRoll: () -> Void
    var isMyTurn: Bool = false
    let yakuName: ([Int]) -> String   // 追加

    var body: some View {
        VStack {
            Text(title).font(.title2)

            HStack {
                Spacer()
                ForEach(0..<3) { index in
                    Group {
                        if !isRolling && !isRolled && diceNumbers[index] == 1 {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white)
                                    .frame(width: 80, height: 80)
                                    .shadow(radius: 2)
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black, lineWidth: 7))
                                Text("?").font(.system(size: 48, weight: .bold)).foregroundColor(.black)
                            }
                        } else {
                            Image(systemName: "die.face.\(diceNumbers[index])")
                                .resizable()
                                .frame(width: 80, height: 80)
                        }
                    }
                    .scaleEffect(scales[index])
                    Spacer()
                }
            }

            // ここを役名に変更
            Text(isRolled ? yakuName(diceNumbers) : "")
                .font(.title2)
                .padding()

            if isMyTurn && !isRolling && !isRolled {
                Button("振れ！", action: onRoll)
                    .font(.title)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(radius: 4)
            }
        }
    }
}
