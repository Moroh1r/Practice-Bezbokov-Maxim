//
//  Card.swift
//  monopoly
//
//  Created by Maximetrious on 02.12.2025.
//

import Foundation

struct Card: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let action: CardAction
    let deckType: DeckType
    
    enum CardAction {
        case receiveMoney(amount: Int)
        case payMoney(amount: Int)
        case moveTo(position: Int)
        case moveSteps(steps: Int)
        case goToJail
        case getOutOfJailFree
        case payEachPlayer(amount: Int)
        case collectFromEachPlayer(amount: Int)
        case repairHouses(perHouse: Int, perHotel: Int)
        case advanceToNearest(type: PropertyGroup)
    }
    
    enum DeckType {
        case chance
        case communityChest
    }
}

class CardDeck {
    static func createChanceDeck() -> [Card] {
        return [
            Card(
                title: "Аванс",
                description: "Получите 200$",
                icon: "dollarsign.circle.fill",
                action: .receiveMoney(amount: 200),
                deckType: .chance
            ),
            Card(
                title: "Штраф за скорость",
                description: "Заплатите 50$",
                icon: "exclamationmark.triangle.fill",
                action: .payMoney(amount: 50),
                deckType: .chance
            ),
            Card(
                title: "Вернитесь на Старт",
                description: "Переместитесь на Старт",
                icon: "flag.fill",
                action: .moveTo(position: 0),
                deckType: .chance
            ),
            Card(
                title: "Отправляйтесь в тюрьму",
                description: "Переместитесь в тюрьму",
                icon: "lock.fill",
                action: .goToJail,
                deckType: .chance
            ),
            Card(
                title: "Освобождение из тюрьмы",
                description: "Сохраните эту карту",
                icon: "key.fill",
                action: .getOutOfJailFree,
                deckType: .chance
            ),
            Card(
                title: "Прогулка по городу",
                description: "Переместитесь на 3 клетки вперед",
                icon: "figure.walk",
                action: .moveSteps(steps: 3),
                deckType: .chance
            ),
            Card(
                title: "Банковский дивиденд",
                description: "Получите 100$",
                icon: "banknote.fill",
                action: .receiveMoney(amount: 100),
                deckType: .chance
            ),
            Card(
                title: "Налог на роскошь",
                description: "Заплатите 100$",
                icon: "building.columns.fill",
                action: .payMoney(amount: 100),
                deckType: .chance
            )
        ]
    }
    
    static func createCommunityChestDeck() -> [Card] {
        return [
            Card(
                title: "Врачебные услуги",
                description: "Заплатите 100$",
                icon: "stethoscope",
                action: .payMoney(amount: 100),
                deckType: .communityChest
            ),
            Card(
                title: "Рождественский фонд",
                description: "Получите 100$",
                icon: "gift.fill",
                action: .receiveMoney(amount: 100),
                deckType: .communityChest
            ),
            Card(
                title: "День рождения",
                description: "Получите по 10$ от каждого игрока",
                icon: "birthday.cake.fill",
                action: .collectFromEachPlayer(amount: 10),
                deckType: .communityChest
            ),
            Card(
                title: "Освобождение из тюрьмы",
                description: "Сохраните эту карту",
                icon: "key.fill",
                action: .getOutOfJailFree,
                deckType: .communityChest
            ),
            Card(
                title: "Оплата больничного",
                description: "Заплатите 50$",
                icon: "cross.case.fill",
                action: .payMoney(amount: 50),
                deckType: .communityChest
            ),
            Card(
                title: "Акции приносят доход",
                description: "Получите 50$",
                icon: "chart.line.uptrend.xyaxis",
                action: .receiveMoney(amount: 50),
                deckType: .communityChest
            ),
            Card(
                title: "Вернитесь на Старт",
                description: "Переместитесь на Старт",
                icon: "flag.fill",
                action: .moveTo(position: 0),
                deckType: .communityChest
            ),
            Card(
                title: "Оплата обучения",
                description: "Заплатите 150$",
                icon: "graduationcap.fill",
                action: .payMoney(amount: 150),
                deckType: .communityChest
            )
        ]
    }
    
    static func shuffleDeck(_ deck: [Card]) -> [Card] {
        return deck.shuffled()
    }
}
