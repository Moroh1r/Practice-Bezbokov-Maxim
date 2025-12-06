//
//  GameEvent.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation
import SwiftUI

struct GameEvent: Identifiable {
    let id = UUID()
    let turn: Int
    let playerName: String
    let description: String
    let timestamp: Date
    let type: EventType
    
    enum EventType {
        case diceRoll, property, trade, card, jail, money, move
        
        var icon: String {
            switch self {
            case .diceRoll: return "dice.fill"
            case .property: return "building.2.fill"
            case .trade: return "arrow.left.arrow.right"
            case .card: return "suit.diamond.fill"
            case .jail: return "lock.fill"
            case .money: return "dollarsign.circle.fill"
            case .move: return "figure.walk"
            }
        }
        
        var color: Color {
            switch self {
            case .diceRoll: return .blue
            case .property: return .green
            case .trade: return .orange
            case .card: return .yellow
            case .jail: return .red
            case .money: return .green
            case .move: return .purple
            }
        }
    }
}
