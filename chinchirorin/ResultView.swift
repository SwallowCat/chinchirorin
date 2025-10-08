//
//  ResultView.swift
//  chinchirorin
//
//  Created by Ryoya Nakano on 2025/07/28.
//


import SwiftUI

struct ResultView: View {
    let myScore: Int
    let opponentScore: Int
    let resultText: String
    let onReset: () -> Void

    var body: some View {
        VStack {
            Text("結果").font(.largeTitle).padding()
            Text("あなた: \(myScore)").padding(.top)
            Text("相手: \(opponentScore)")
            Text(resultText)
                .font(.title)
                .foregroundColor(.blue)
                .padding()
            Button("もう一度", action: onReset).padding()
        }
    }
}
