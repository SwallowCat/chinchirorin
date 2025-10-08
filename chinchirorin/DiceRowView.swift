// chinchirorin/DiceRowView.swift の改善例

import SwiftUI

struct DiceRowView: View {
    let diceNumbers: [Int]
    var scales: [CGFloat] = [1.0, 1.0, 1.0]
    var isOpponent: Bool = false

    @State private var rotations: [Double] = [0, 0, 0]
    @State private var opacities: [Double] = [1, 1, 1]

    var body: some View {
        HStack {
            Spacer()
            ForEach(0..<3) { index in
                Image(systemName: "die.face.\(diceNumbers[index])")
                    .resizable()
                    .frame(width: isOpponent ? 40 : 50, height: isOpponent ? 40 : 50)
                    .scaleEffect(scales[index])
                    .rotationEffect(.degrees(rotations[index]))
                    .opacity(opacities[index])
                    .animation(.spring(), value: scales[index])
                    .animation(.easeInOut(duration: 0.4), value: rotations[index])
                    .animation(.easeInOut(duration: 0.4), value: opacities[index])
                    .onChange(of: diceNumbers[index]) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            rotations[index] += 360
                            opacities[index] = 0.3
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                opacities[index] = 1.0
                            }
                        }
                    }
                Spacer()
            }
        }
    }
}
