//
//  Enums.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation

enum PropertyGroup: CaseIterable {
    case brown, lightBlue, pink, orange, red, yellow, green, darkBlue
    case railroad
    case utility
    
    var displayName: String {
        switch self {
        case .brown: return "Коричневый"
        case .lightBlue: return "Голубой"
        case .pink: return "Розовый"
        case .orange: return "Оранжевый"
        case .red: return "Красный"
        case .yellow: return "Желтый"
        case .green: return "Зеленый"
        case .darkBlue: return "Синий"
        case .railroad: return "Железная дорога"
        case .utility: return "Коммунальное"
        }
    }
}

enum PlayerToken: CaseIterable {
    case car, dog, hat, ship, thimble, boot
    
    var displayName: String {
        switch self {
        case .car: return "Машина"
        case .dog: return "Собака"
        case .hat: return "Шляпа"
        case .ship: return "Корабль"
        case .thimble: return "Наперсток"
        case .boot: return "Сапог"
        }
    }
}

enum GamePhase {
    case waitingForRoll
    case moving
    case propertyAction
    case auction
    case trading
    case gameOver
}

enum GameScreen {
    case mainMenu
    case playerSelection
    case gameBoard
    case gameOver
    case rules 
}

enum ActionType {
    case go
    case communityChest
    case chance
    case incomeTax
    case luxuryTax
    case goToJail
    case freeParking
    case jail
}

enum PlayerAction {
    case waitingForRoll
    case moving
    case buyingProperty
    case payingRent
    case drawingCard
    case inJail
}

enum ToastType {
    case info, success, warning, error
}
