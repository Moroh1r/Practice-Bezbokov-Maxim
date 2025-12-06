//
//  GameManager.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation
import AVFoundation

class GameManager: ObservableObject {
    @Published var players: [Player]
    @Published var currentPlayerIndex: Int
    @Published var board: [BoardSpace]
    @Published var gamePhase: GamePhase
    @Published var diceResult: (Int, Int) = (0, 0)
    @Published var currentCard: Card?
    @Published var showingCard = false
    @Published var isRollingDice = false
    @Published var jailOptionsVisible = false
    @Published var showPropertyAction = false
    @Published var currentPropertyAction: Property?
    @Published var tradeProposals: [TradeProposal] = []
    @Published var tradeNotifications: [TradeNotification] = []
    @Published var activeTrade: TradeProposal?
    @Published var showPropertyManagement = false
    @Published var selectedPropertyForManagement: Property?
    @Published var gameEvents: [GameEvent] = []
    @Published var currentTurn = 1
    
    // Колоды карт
    private var chanceDeck: [Card]
    private var communityChestDeck: [Card]
    private var chanceDiscardPile: [Card] = []
    private var communityChestDiscardPile: [Card] = []
    
    // Текущий игрок
    var currentPlayer: Player {
        guard players.indices.contains(currentPlayerIndex) else {
            return Player(name: "Ошибка", token: .car, balance: 0)
        }
        return players[currentPlayerIndex]
    }
    
    // Инициализация
    init(players: [Player]) {
        self.players = players
        self.currentPlayerIndex = 0
        self.board = BoardConfigurator.createStandardBoard()
        self.gamePhase = .waitingForRoll
        
        self.chanceDeck = CardDeck.createChanceDeck().shuffled()
        self.communityChestDeck = CardDeck.createCommunityChestDeck().shuffled()
        
        // Записываем начальное событие
        recordEvent("Началась новая игра", type: .move)
        recordEvent("Ход \(currentTurn): \(players.first?.name ?? "") начинает", type: .move)
    }
    
    // MARK: - Структуры для торговли
    
    struct TradeProposal: Identifiable {
        let id = UUID()
        let fromPlayer: Player
        let toPlayer: Player
        let offerMoney: Int
        let requestMoney: Int
        let offerProperties: [Property]
        let requestProperties: [Property]
        let createdAt = Date()
        var isAccepted = false
        var isRejected = false
    }
    
    struct TradeNotification: Identifiable {
        let id = UUID()
        let proposal: TradeProposal
        let createdAt = Date()
        var isRead = false
    }
    
    // MARK: - Система событий
    
    private func recordEvent(_ description: String, type: GameEvent.EventType) {
        let event = GameEvent(
            turn: currentTurn,
            playerName: currentPlayer.name,
            description: description,
            timestamp: Date(),
            type: type
        )
        gameEvents.insert(event, at: 0)
        objectWillChange.send()
    }
    
    private func recordDiceRoll(die1: Int, die2: Int) {
        let description = "Бросил кубики: \(die1) и \(die2)"
        recordEvent(description, type: .diceRoll)
    }
    
    private func recordMove(from: Int, to: Int, steps: Int) {
        let fromSpace = board[from].name
        let toSpace = board[to].name
        let description = "Переместился с \(fromSpace) на \(toSpace) (\(steps) шагов)"
        recordEvent(description, type: .move)
    }
    
    private func recordPropertyAction(property: Property, action: String) {
        let description = "\(action) \(property.name)"
        recordEvent(description, type: .property)
    }
    
    private func recordMoneyAction(amount: Int, action: String) {
        let description = "\(action) \(amount)$"
        recordEvent(description, type: .money)
    }
    
    private func recordCardAction(card: Card) {
        let description = "Вытянул карту: \(card.title)"
        recordEvent(description, type: .card)
    }
    
    private func recordJailAction(action: String) {
        let description = "\(action)"
        recordEvent(description, type: .jail)
    }
    
    private func recordTradeAction(action: String, otherPlayer: Player? = nil) {
        var description = action
        if let otherPlayer = otherPlayer {
            description += " с \(otherPlayer.name)"
        }
        recordEvent(description, type: .trade)
    }
    
    func clearEvents() {
        gameEvents.removeAll()
        objectWillChange.send()
    }
    
    // MARK: - Основные игровые действия
    
    func rollDice() {
        if isRollingDice { return }
        if currentPlayer.isInJail && jailOptionsVisible { return }
        
        isRollingDice = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let die1 = Int.random(in: 1...6)
            let die2 = Int.random(in: 1...6)
            self.diceResult = (die1, die2)
            self.isRollingDice = false
            
            self.recordDiceRoll(die1: die1, die2: die2)
            
            if self.currentPlayer.isInJail {
                self.handleJailTurn(die1: die1, die2: die2)
            } else {
                self.moveCurrentPlayer(steps: die1 + die2)
            }
            
            self.objectWillChange.send()
        }
    }
    
    private func handleJailTurn(die1: Int, die2: Int) {
        currentPlayer.jailTurns += 1
        
        if die1 == die2 {
            currentPlayer.isInJail = false
            currentPlayer.jailTurns = 0
            recordJailAction(action: "Вышел из тюрьмы с дублем")
            moveCurrentPlayer(steps: die1 + die2)
        }
        else if currentPlayer.jailTurns >= 3 {
            jailOptionsVisible = true
            recordJailAction(action: "3 хода в тюрьме. Нужно заплатить 50$")
        }
    }
    
    private func moveCurrentPlayer(steps: Int) {
        let oldPosition = currentPlayer.position
        let newPosition = (currentPlayer.position + steps) % board.count
        currentPlayer.position = newPosition
        
        if oldPosition > newPosition {
            currentPlayer.receive(200)
            recordMoneyAction(amount: 200, action: "Прошел СТАРТ, получил")
        }
        
        recordMove(from: oldPosition, to: newPosition, steps: steps)
        
        handleLandingOnSpace(at: newPosition)
    }
    
    private func handleLandingOnSpace(at position: Int) {
        guard position < board.count else { return }
        let space = board[position]
        
        if let property = space as? Property {
            handlePropertyLanding(property)
        } else if let actionSpace = space as? ActionSpace {
            handleActionSpaceLanding(actionSpace)
        }
    }
    
    private func handleActionSpaceLanding(_ space: ActionSpace) {
        switch space.actionType {
        case .go:
            currentPlayer.receive(200)
            
        case .communityChest:
            drawCommunityChestCard()
            
        case .chance:
            drawChanceCard()
            
        case .incomeTax:
            let tax = min(200, currentPlayer.balance / 10)
            let _ = currentPlayer.pay(tax)
            recordMoneyAction(amount: tax, action: "Заплатил налог на доход")
            
        case .luxuryTax:
            let _ = currentPlayer.pay(75)
            recordMoneyAction(amount: 75, action: "Заплатил налог на роскошь")
            
        case .goToJail:
            sendToJail()
            
        case .freeParking, .jail:
            break
        }
        
        objectWillChange.send()
    }
    
    private func sendToJail() {
        currentPlayer.position = 10
        currentPlayer.isInJail = true
        currentPlayer.jailTurns = 0
        recordJailAction(action: "Отправлен в тюрьму")
        objectWillChange.send()
    }
    
    func payJailFine() {
        if currentPlayer.canAfford(50) {
            let paid = currentPlayer.pay(50)
            if paid {
                currentPlayer.isInJail = false
                currentPlayer.jailTurns = 0
                jailOptionsVisible = false
                recordJailAction(action: "Заплатил 50$ за выход из тюрьмы")
            }
        }
        objectWillChange.send()
    }
    
    func useGetOutOfJailCard() {
        if currentPlayer.getOutOfJailCards > 0 {
            currentPlayer.getOutOfJailCards -= 1
            currentPlayer.isInJail = false
            currentPlayer.jailTurns = 0
            jailOptionsVisible = false
            recordJailAction(action: "Использовал карту освобождения")
        }
        objectWillChange.send()
    }
    
    func stayInJail() {
        jailOptionsVisible = false
        recordJailAction(action: "Остается в тюрьме")
        objectWillChange.send()
    }
    
    private func drawChanceCard() {
        if chanceDeck.isEmpty {
            chanceDeck = chanceDiscardPile.shuffled()
            chanceDiscardPile.removeAll()
        }
        
        if let card = chanceDeck.popLast() {
            currentCard = card
            showingCard = true
            executeCardAction(card)
            chanceDiscardPile.append(card)
            recordCardAction(card: card)
        }
    }
    
    private func drawCommunityChestCard() {
        if communityChestDeck.isEmpty {
            communityChestDeck = communityChestDiscardPile.shuffled()
            communityChestDiscardPile.removeAll()
        }
        
        if let card = communityChestDeck.popLast() {
            currentCard = card
            showingCard = true
            executeCardAction(card)
            communityChestDiscardPile.append(card)
            recordCardAction(card: card)
        }
    }
    
    private func executeCardAction(_ card: Card) {
        switch card.action {
        case .receiveMoney(let amount):
            currentPlayer.receive(amount)
            recordMoneyAction(amount: amount, action: "Получил по карте")
            
        case .payMoney(let amount):
            let _ = currentPlayer.pay(amount)
            recordMoneyAction(amount: amount, action: "Заплатил по карте")
            
        case .moveTo(let position):
            currentPlayer.position = position
            handleLandingOnSpace(at: position)
            recordEvent("Перемещен на позицию \(position) по карте", type: .move)
            
        case .moveSteps(let steps):
            let newPosition = (currentPlayer.position + steps) % board.count
            currentPlayer.position = newPosition
            handleLandingOnSpace(at: newPosition)
            recordEvent("Перемещен на \(steps) шагов по карте", type: .move)
            
        case .goToJail:
            sendToJail()
            
        case .getOutOfJailFree:
            currentPlayer.getOutOfJailCards += 1
            recordEvent("Получил карту освобождения из тюрьмы", type: .card)
            
        case .payEachPlayer(let amount):
            for player in players where player.id != currentPlayer.id {
                if currentPlayer.pay(amount) {
                    player.receive(amount)
                }
            }
            recordMoneyAction(amount: amount, action: "Заплатил каждому игроку")
            
        case .collectFromEachPlayer(let amount):
            for player in players where player.id != currentPlayer.id {
                if player.pay(amount) {
                    currentPlayer.receive(amount)
                }
            }
            recordMoneyAction(amount: amount, action: "Получил от каждого игрока")
            
        case .repairHouses(let perHouse, let perHotel):
            var totalCost = 0
            for property in currentPlayer.properties {
                if property.canBuildHouses {
                    if property.hasHotel {
                        totalCost += perHotel
                    } else {
                        totalCost += property.houseCount * perHouse
                    }
                }
            }
            
            if totalCost > 0 {
                let _ = currentPlayer.pay(totalCost)
                recordMoneyAction(amount: totalCost, action: "Заплатил за ремонт домов")
            }
            
        case .advanceToNearest(let type):
            var found = false
            var newPosition = currentPlayer.position
            
            while !found {
                newPosition = (newPosition + 1) % board.count
                if let property = board[newPosition] as? Property {
                    if property.group == type {
                        found = true
                        currentPlayer.position = newPosition
                        handleLandingOnSpace(at: newPosition)
                        recordPropertyAction(property: property, action: "Перемещен к ближайшей")
                    }
                }
            }
        }
        
        objectWillChange.send()
    }
    
    private func handlePropertyLanding(_ property: Property) {
        if property.owner == nil {
            showPropertyAction = true
            currentPropertyAction = property
            recordPropertyAction(property: property, action: "Попал на свободную недвижимость")
        } else if let owner = property.owner, owner.id != currentPlayer.id {
            let rent = property.currentRent
            recordPropertyAction(property: property, action: "Платит аренду \(rent)$ за")
            let paid = currentPlayer.pay(rent)
            if paid {
                owner.receive(rent)
            } else {
                handleBankruptcy(currentPlayer, to: owner, amount: rent)
            }
        } else {
            recordPropertyAction(property: property, action: "На своей недвижимости")
        }
        
        objectWillChange.send()
    }
    
    // MARK: - Банкротство
    
    func handleBankruptcy(_ debtor: Player, to creditor: Player?, amount: Int) {
        if let creditor = creditor {
            for property in debtor.properties {
                property.setOwner(creditor)
                creditor.properties.append(property)
                recordPropertyAction(property: property, action: "Перешла к \(creditor.name) из-за банкротства")
            }
        }
        
        if let index = players.firstIndex(where: { $0.id == debtor.id }) {
            players.remove(at: index)
            recordEvent("\(debtor.name) объявлен банкротом и выбывает из игры", type: .money)
            
            if players.count == 1 {
                gamePhase = .gameOver
                recordEvent("Игра окончена! Победитель: \(players.first?.name ?? "")", type: .move)
            }
        }
        
        objectWillChange.send()
    }
    
    // MARK: - Покупка и управление недвижимостью
    
    func buyProperty(_ property: Property) {
        if currentPlayer.canAfford(property.purchasePrice) {
            let paid = currentPlayer.pay(property.purchasePrice)
            if paid {
                property.setOwner(currentPlayer)
                
                if !currentPlayer.properties.contains(where: { $0.id == property.id }) {
                    currentPlayer.properties.append(property)
                }
                
                showPropertyAction = false
                currentPropertyAction = nil
                
                recordPropertyAction(property: property, action: "Купил")
                recordMoneyAction(amount: property.purchasePrice, action: "Заплатил за недвижимость")
                
                objectWillChange.send()
                property.objectWillChange.send()
            }
        }
    }
    
    func skipBuyingProperty() {
        showPropertyAction = false
        currentPropertyAction = nil
        recordEvent("Отказался от покупки недвижимости", type: .property)
        objectWillChange.send()
    }
    
    // MARK: - Строительство домов и отелей
    
    func ownsAllPropertiesInGroup(_ group: PropertyGroup, player: Player) -> Bool {
        let groupProperties = board.compactMap { $0 as? Property }.filter { $0.group == group }
        
        if group == .utility || group == .railroad {
            return true
        }
        
        return groupProperties.allSatisfy { property in
            property.owner?.id == player.id
        }
    }
    
    func hasUniformHouseDistribution(in group: PropertyGroup, for property: Property) -> Bool {
        guard property.canBuildHouses else { return false }
        
        let groupProperties = board.compactMap { $0 as? Property }.filter { $0.group == group }
        
        let houseCounts = groupProperties.map { $0.houseCount }
        let minHouses = houseCounts.min() ?? 0
        let maxHouses = houseCounts.max() ?? 0
        
        return maxHouses - minHouses <= 1
    }
    
    func canBuildHouse(on property: Property) -> Bool {
        guard let owner = property.owner,
              owner.id == currentPlayer.id,
              property.canBuildHouse,
              currentPlayer.canAfford(property.buildingCost ?? 0),
              ownsAllPropertiesInGroup(property.group, player: currentPlayer),
              hasUniformHouseDistribution(in: property.group, for: property),
              !property.isMortgaged else {
            return false
        }
        return true
    }
    
    func buildHouse(on property: Property) -> Bool {
        guard canBuildHouse(on: property),
              let buildingCost = property.buildingCost else {
            return false
        }
        
        let paid = currentPlayer.pay(buildingCost)
        guard paid else { return false }
        
        property.houseCount += 1
        
        recordPropertyAction(property: property, action: "Построил дом на")
        recordMoneyAction(amount: buildingCost, action: "Заплатил за строительство дома")
        
        objectWillChange.send()
        property.objectWillChange.send()
        return true
    }
    
    func canBuildHotel(on property: Property) -> Bool {
        guard let owner = property.owner,
              owner.id == currentPlayer.id,
              property.canBuildHotel,
              currentPlayer.canAfford(property.buildingCost ?? 0),
              ownsAllPropertiesInGroup(property.group, player: currentPlayer),
              !property.isMortgaged else {
            return false
        }
        return true
    }
    
    func buildHotel(on property: Property) -> Bool {
        guard canBuildHotel(on: property),
              let buildingCost = property.buildingCost else {
            return false
        }
        
        let paid = currentPlayer.pay(buildingCost)
        guard paid else { return false }
        
        property.houseCount = 0
        property.hasHotel = true
        
        recordPropertyAction(property: property, action: "Построил отель на")
        recordMoneyAction(amount: buildingCost, action: "Заплатил за строительство отеля")
        
        objectWillChange.send()
        property.objectWillChange.send()
        return true
    }
    
    func sellHouse(from property: Property) -> Bool {
        guard let owner = property.owner,
              owner.id == currentPlayer.id,
              property.canSellHouse,
              hasUniformHouseDistribution(in: property.group, for: property) else {
            return false
        }
        
        let sellPrice = property.houseSellPrice
        property.houseCount -= 1
        currentPlayer.receive(sellPrice)
        
        recordPropertyAction(property: property, action: "Продал дом на")
        recordMoneyAction(amount: sellPrice, action: "Получил от продажи дома")
        
        objectWillChange.send()
        property.objectWillChange.send()
        return true
    }
    
    func sellHotel(from property: Property) -> Bool {
        guard let owner = property.owner,
              owner.id == currentPlayer.id,
              property.canSellHotel else {
            return false
        }
        
        let sellPrice = property.hotelSellPrice
        property.hasHotel = false
        property.houseCount = 4
        currentPlayer.receive(sellPrice)
        
        recordPropertyAction(property: property, action: "Продал отель на")
        recordMoneyAction(amount: sellPrice, action: "Получил от продажи отеля")
        
        objectWillChange.send()
        property.objectWillChange.send()
        return true
    }
    
    func mortgageProperty(_ property: Property) -> Bool {
        guard let owner = property.owner,
              owner.id == currentPlayer.id,
              !property.isMortgaged,
              property.houseCount == 0,
              !property.hasHotel else {
            return false
        }
        
        property.isMortgaged = true
        owner.receive(property.mortgageValue)
        
        recordPropertyAction(property: property, action: "Заложил")
        recordMoneyAction(amount: property.mortgageValue, action: "Получил от залога")
        
        objectWillChange.send()
        property.objectWillChange.send()
        return true
    }
    
    func unmortgageProperty(_ property: Property) -> Bool {
        guard let owner = property.owner,
              owner.id == currentPlayer.id,
              property.isMortgaged,
              owner.canAfford(property.mortgageValue * 110 / 100) else {
            return false
        }
        
        let unmortgageCost = property.mortgageValue * 110 / 100
        owner.pay(unmortgageCost)
        property.isMortgaged = false
        
        recordPropertyAction(property: property, action: "Выкупил из залога")
        recordMoneyAction(amount: unmortgageCost, action: "Заплатил за выкуп из залога")
        
        objectWillChange.send()
        property.objectWillChange.send()
        return true
    }
    
    func openPropertyManagement(for property: Property) {
        if let index = board.firstIndex(where: {
            if let prop = $0 as? Property {
                return prop.id == property.id
            }
            return false
        }) {
            if let boardProperty = board[index] as? Property {
                selectedPropertyForManagement = boardProperty
                showPropertyManagement = true
            }
        }
    }
    
    func closePropertyManagement() {
        selectedPropertyForManagement = nil
        showPropertyManagement = false
    }
    
    func getBuildableProperties(for player: Player) -> [Property] {
        return player.properties.filter { property in
            property.canBuildHouses &&
            property.owner?.id == player.id &&
            ownsAllPropertiesInGroup(property.group, player: player)
        }
    }
    
    // MARK: - Торговая система
    
    func proposeTrade(to player: Player,
                      offerMoney: Int,
                      requestMoney: Int,
                      offerProperties: [Property],
                      requestProperties: [Property]) -> Bool {
        
        guard offerMoney >= 0 && requestMoney >= 0 else { return false }
        
        if offerMoney > 0 && !currentPlayer.canAfford(offerMoney) { return false }
        if requestMoney > 0 && !player.canAfford(requestMoney) { return false }
        
        for property in offerProperties {
            guard property.owner?.id == currentPlayer.id else { return false }
        }
        
        for property in requestProperties {
            guard property.owner?.id == player.id else { return false }
        }
        
        let proposal = TradeProposal(
            fromPlayer: currentPlayer,
            toPlayer: player,
            offerMoney: offerMoney,
            requestMoney: requestMoney,
            offerProperties: offerProperties,
            requestProperties: requestProperties
        )
        
        tradeProposals.append(proposal)
        activeTrade = proposal
        
        let notification = TradeNotification(proposal: proposal)
        tradeNotifications.append(notification)
        
        recordTradeAction(action: "Предложил сделку", otherPlayer: player)
        
        objectWillChange.send()
        AudioServicesPlaySystemSound(1003)
        
        return true
    }
    
    func acceptTrade(_ proposal: TradeProposal) -> Bool {
        guard !proposal.isAccepted && !proposal.isRejected else { return false }
        
        let success = executeTrade(
            from: proposal.fromPlayer,
            to: proposal.toPlayer,
            offerMoney: proposal.offerMoney,
            requestMoney: proposal.requestMoney,
            offerProperties: proposal.offerProperties,
            requestProperties: proposal.requestProperties
        )
        
        if success {
            if let index = tradeProposals.firstIndex(where: { $0.id == proposal.id }) {
                var updatedProposal = tradeProposals[index]
                updatedProposal.isAccepted = true
                tradeProposals[index] = updatedProposal
            }
            activeTrade = nil
            
            if let notificationIndex = tradeNotifications.firstIndex(where: { $0.proposal.id == proposal.id }) {
                tradeNotifications[notificationIndex].isRead = true
            }
            
            recordTradeAction(action: "Принял сделку", otherPlayer: proposal.fromPlayer)
        }
        
        return success
    }
    
    func rejectTrade(_ proposal: TradeProposal) {
        if let index = tradeProposals.firstIndex(where: { $0.id == proposal.id }) {
            var updatedProposal = tradeProposals[index]
            updatedProposal.isRejected = true
            tradeProposals[index] = updatedProposal
        }
        activeTrade = nil
        
        if let notificationIndex = tradeNotifications.firstIndex(where: { $0.proposal.id == proposal.id }) {
            tradeNotifications[notificationIndex].isRead = true
        }
        
        recordTradeAction(action: "Отклонил сделку", otherPlayer: proposal.fromPlayer)
        
        objectWillChange.send()
    }
    
    private func executeTrade(from fromPlayer: Player,
                              to toPlayer: Player,
                              offerMoney: Int,
                              requestMoney: Int,
                              offerProperties: [Property],
                              requestProperties: [Property]) -> Bool {
        
        if offerMoney > 0 {
            let paid = fromPlayer.pay(offerMoney)
            if paid {
                toPlayer.receive(offerMoney)
            } else {
                return false
            }
        }
        
        if requestMoney > 0 {
            let paid = toPlayer.pay(requestMoney)
            if paid {
                fromPlayer.receive(requestMoney)
            } else {
                return false
            }
        }
        
        for property in offerProperties {
            property.setOwner(toPlayer)
            
            if let index = fromPlayer.properties.firstIndex(where: { $0.id == property.id }) {
                fromPlayer.properties.remove(at: index)
            }
            
            toPlayer.properties.append(property)
        }
        
        for property in requestProperties {
            property.setOwner(fromPlayer)
            
            if let index = toPlayer.properties.firstIndex(where: { $0.id == property.id }) {
                toPlayer.properties.remove(at: index)
            }
            
            fromPlayer.properties.append(property)
        }
        
        objectWillChange.send()
        return true
    }
    
    func getTradeNotifications(for player: Player) -> [TradeNotification] {
        return tradeNotifications.filter {
            $0.proposal.toPlayer.id == player.id &&
            !$0.isRead
        }
    }
    
    func markNotificationAsRead(_ notification: TradeNotification) {
        if let index = tradeNotifications.firstIndex(where: { $0.id == notification.id }) {
            tradeNotifications[index].isRead = true
        }
    }
    
    func getActiveTradeProposals(for player: Player) -> [TradeProposal] {
        return tradeProposals.filter {
            $0.toPlayer.id == player.id &&
            !$0.isAccepted &&
            !$0.isRejected
        }
    }
    
    func clearOldTradeProposals() {
        let oneMinuteAgo = Date().addingTimeInterval(-60)
        tradeProposals.removeAll { proposal in
            proposal.createdAt < oneMinuteAgo && (proposal.isAccepted || proposal.isRejected)
        }
    }
    
    // MARK: - Завершение хода
    
    func endTurn() {
        clearOldTradeProposals()
        
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
        
        if currentPlayerIndex == 0 {
            currentTurn += 1
            recordEvent("Начался ход \(currentTurn)", type: .move)
        }
        
        gamePhase = .waitingForRoll
        
        showingCard = false
        currentCard = nil
        showPropertyAction = false
        currentPropertyAction = nil
        activeTrade = nil
        showPropertyManagement = false
        selectedPropertyForManagement = nil
        
        recordEvent("Завершил ход. Следующий игрок: \(currentPlayer.name)", type: .move)
        
        objectWillChange.send()
    }
    
    func closeCard() {
        showingCard = false
        currentCard = nil
        objectWillChange.send()
    }
    
    // MARK: - Информационные методы
    
    func getCurrentSpaceName() -> String {
        let position = currentPlayer.position
        guard position < board.count else { return "Неизвестно" }
        return board[position].name
    }
    
    func getCurrentSpaceInfo() -> String {
        let position = currentPlayer.position
        guard position < board.count else { return "Неизвестно" }
        
        let space = board[position]
        var info = "\(position): \(space.name)"
        
        if let property = space as? Property {
            if let owner = property.owner {
                info += " (Владелец: \(owner.name))"
            } else {
                info += " (Свободна - \(property.purchasePrice)$)"
            }
        }
        
        return info
    }
    
    func getBoardInfo() -> String {
        return "Доска: \(board.count) клеток, Текущая позиция: \(currentPlayer.position)"
    }
    
    func getOtherPlayers() -> [Player] {
        return players.filter { $0.id != currentPlayer.id }
    }
    
    // MARK: - Утилитарные методы
    
    func getProperty(at position: Int) -> Property? {
        guard position < board.count else { return nil }
        return board[position] as? Property
    }
    
    func getPropertiesOwned(by player: Player) -> [Property] {
        return board.compactMap { $0 as? Property }.filter { $0.owner?.id == player.id }
    }
    
    func getPropertiesByGroup(_ group: PropertyGroup) -> [Property] {
        return board.compactMap { $0 as? Property }.filter { $0.group == group }
    }
    
    func getTotalPropertyValue(for player: Player) -> Int {
        return player.properties.reduce(0) { $0 + $1.propertyValue }
    }
    
    func getTotalPlayerValue(for player: Player) -> Int {
        return player.balance + getTotalPropertyValue(for: player)
    }
    
    func isPlayerBankrupt(_ player: Player) -> Bool {
        return player.balance < 0 && player.properties.isEmpty
    }
    
    func canPlayerBuildAnywhere(_ player: Player) -> Bool {
        return player.properties.contains { property in
            property.canBuildHouses &&
            property.owner?.id == player.id &&
            ownsAllPropertiesInGroup(property.group, player: player)
        }
    }
    
    // MARK: - Методы проверки условий победы
    
    func checkForWinner() -> Player? {
        let alivePlayers = players.filter { !isPlayerBankrupt($0) }
        
        if alivePlayers.count == 1 {
            return alivePlayers.first
        }
        
        for player in players {
            let monopolyGroups = getMonopolyGroups(for: player)
            if monopolyGroups.count >= 3 {
                return player
            }
        }
        
        return nil
    }
    
    private func getMonopolyGroups(for player: Player) -> [PropertyGroup] {
        var monopolyGroups: [PropertyGroup] = []
        
        for group in PropertyGroup.allCases {
            if group == .utility || group == .railroad {
                continue
            }
            
            let groupProperties = getPropertiesByGroup(group)
            if !groupProperties.isEmpty && groupProperties.allSatisfy({ $0.owner?.id == player.id }) {
                monopolyGroups.append(group)
            }
        }
        
        return monopolyGroups
    }
    
    // MARK: - Сброс игры
    
    func resetGame() {
        clearEvents()
        currentTurn = 1
        
        for player in players {
            player.balance = 1500
            player.position = 0
            player.properties.removeAll()
            player.isInJail = false
            player.jailTurns = 0
            player.getOutOfJailCards = 0
        }
        
        board = BoardConfigurator.createStandardBoard()
        
        tradeProposals.removeAll()
        tradeNotifications.removeAll()
        activeTrade = nil
        
        chanceDeck = CardDeck.createChanceDeck().shuffled()
        communityChestDeck = CardDeck.createCommunityChestDeck().shuffled()
        chanceDiscardPile.removeAll()
        communityChestDiscardPile.removeAll()
        
        currentPlayerIndex = 0
        gamePhase = .waitingForRoll
        diceResult = (0, 0)
        currentCard = nil
        showingCard = false
        isRollingDice = false
        jailOptionsVisible = false
        showPropertyAction = false
        currentPropertyAction = nil
        showPropertyManagement = false
        selectedPropertyForManagement = nil
        
        recordEvent("Началась новая игра", type: .move)
        recordEvent("Ход \(currentTurn): \(players.first?.name ?? "") начинает", type: .move)
        
        objectWillChange.send()
    }
    
    // MARK: - Автоматические действия
    
    func autoEndTurnIfPossible() -> Bool {
        if currentPlayer.isInJail && !jailOptionsVisible && currentPlayer.jailTurns >= 3 {
            endTurn()
            return true
        }
        
        if !showPropertyAction && !showingCard && !jailOptionsVisible && !showPropertyManagement {
            endTurn()
            return true
        }
        
        return false
    }
    
    // MARK: - Вспомогательные методы для UI
    
    func shouldShowTradeButton() -> Bool {
        return !getTradeNotifications(for: currentPlayer).isEmpty || !getOtherPlayers().isEmpty
    }
    
    func shouldShowPropertyManagementButton() -> Bool {
        let currentSpace = board[currentPlayer.position]
        return currentSpace is Property
    }
    
    func shouldShowBuyButton() -> Bool {
        let currentSpace = board[currentPlayer.position]
        if let property = currentSpace as? Property {
            return property.owner == nil && currentPlayer.canAfford(property.purchasePrice) && !currentPlayer.isInJail
        }
        return false
    }
}
