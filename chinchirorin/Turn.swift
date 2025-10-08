//
//  Turn.swift
//  chinchirorin
//
//  Created by Ryoya Nakano on 2025/07/28.
//


import Foundation

enum Turn {
    case player, opponent, result

    var title: String {
        switch self {
        case .player: return "あなたの番"
        case .opponent: return "相手の番"
        case .result: return "結果"
        }
    }
}