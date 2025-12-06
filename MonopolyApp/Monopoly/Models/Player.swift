//
//  Player.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation
import SwiftUI

class Player: ObservableObject, Identifiable, Equatable {
    let id = UUID()
    let name: String
    let token: PlayerToken
    @Published var balance: Int
    @Published var position: Int
    @Published var properties: [Property]
    @Published var isInJail: Bool
    @Published var jailTurns: Int
    @Published var getOutOfJailCards: Int
    
    // Цвет для визуального отображения владения недвижимостью
    var playerColor: Color {
        switch token {
        case .car: return .red
        case .dog: return .brown
        case .hat: return .blue
        case .ship: return .black
        case .thimble: return .orange
        case .boot: return .green
        }
    }
    
    // Иконка для отображения
    var playerIcon: String {
        switch token {
        case .car: return "car.fill"
        case .dog: return "pawprint.fill"
        case .hat: return "hat.fill"
        case .ship: return "ferry.fill"
        case .thimble: return "circle.fill"
        case .boot: return "shoe.fill"
        }
    }
    
    init(name: String, token: PlayerToken, balance: Int = 1500) {
        self.name = name
        self.token = token
        self.balance = balance
        self.position = 0
        self.properties = []
        self.isInJail = false
        self.jailTurns = 0
        self.getOutOfJailCards = 0
    }
    
    func canAfford(_ amount: Int) -> Bool {
        return balance >= amount
    }
    
    func pay(_ amount: Int) -> Bool {
        guard canAfford(amount) else { return false }
        balance -= amount
        return true
    }
    
    func receive(_ amount: Int) {
        balance += amount
    }
    
    static func == (lhs: Player, rhs: Player) -> Bool {
        return lhs.id == rhs.id
    }
}
