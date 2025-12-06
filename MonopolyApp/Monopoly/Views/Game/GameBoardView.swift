//
//  GameBoardView.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import SwiftUI

struct GameBoardView: View {
    @ObservedObject var gameManager: GameManager
    @StateObject private var appState = AppState.shared
    @State private var showOwnersLegend = false
    @State private var showMenuConfirmation = false
    @State private var showEventHistory = false
    
    // Константы для размера доски
    private let boardSize: CGFloat = 350
    
    var body: some View {
        ZStack {
            // Градиентный фон
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.85, green: 0.9, blue: 1.0),
                    Color(red: 0.75, green: 0.8, blue: 0.9)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 15) {
                // Верхняя панель с кнопками меню и владельцев
                HStack(alignment: .top, spacing: 10) {
                    // Левая колонка с кнопками
                    VStack(spacing: 8) {
                        // Кнопка Меню
                        MenuButton(showMenuConfirmation: $showMenuConfirmation)
                        
                        // Кнопка Владельцы
                        OwnersButton(showOwnersLegend: $showOwnersLegend)
                    }
                    .frame(width: 90)
                    
                    Spacer(minLength: 5)
                    
                    // Панель текущего игрока справа с кнопкой истории
                    VStack(spacing: 8) {
                        CurrentPlayerPanel(gameManager: gameManager)
                        
                        // Кнопка хронологии событий
                        EventHistoryButton(
                            showEventHistory: $showEventHistory,
                            gameManager: gameManager
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                Spacer()
                
                // Игровое поле с кубиками внутри
                ZStack {
                    // Сетка клеток
                    BoardGridView(gameManager: gameManager)
                        .frame(width: boardSize, height: boardSize)
                    
                    // Фишки игроков
                    PlayersView(gameManager: gameManager)
                        .frame(width: boardSize, height: boardSize)
                    
                    // Кубики в центре доски
                    HStack(spacing: 15) {
                        DiceView(number: gameManager.diceResult.0,
                                isRolling: gameManager.isRollingDice,
                                color: .blue)
                            .scaleEffect(0.5)
                        
                        DiceView(number: gameManager.diceResult.1,
                                isRolling: gameManager.isRollingDice,
                                color: .red)
                            .scaleEffect(0.5)
                    }
                }
                .frame(width: boardSize, height: boardSize)
                .padding(.vertical, 10)
                
                Spacer()
                
                // Панель управления
                ControlPanelView(gameManager: gameManager)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 15)
            }
        }
        .overlay(cardOverlay)
        .overlay(jailOverlay)
        .overlay(propertyActionOverlay)
        .overlay(propertyManagementOverlay)
        .overlay(ownersLegendOverlay)
        .overlay(menuConfirmationOverlay)
        .overlay(eventHistoryOverlay)
    }
    
    // MARK: - Кнопка меню
    
    private struct MenuButton: View {
        @Binding var showMenuConfirmation: Bool
        
        var body: some View {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showMenuConfirmation = true
                }
            }) {
                Text("МЕНЮ")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.blue,
                                Color.blue.opacity(0.8)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .blue.opacity(0.4), radius: 4, x: 0, y: 2)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }
    
    // MARK: - Кнопка владельцев
    
    private struct OwnersButton: View {
        @Binding var showOwnersLegend: Bool
        
        var body: some View {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showOwnersLegend = true
                }
            }) {
                Text("ВЛАДЕЛЬЦЫ")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 10)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.green,
                                Color.green.opacity(0.8)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .green.opacity(0.4), radius: 4, x: 0, y: 2)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }
    
    // MARK: - Кнопка хронологии событий
    
    private struct EventHistoryButton: View {
        @Binding var showEventHistory: Bool
        @ObservedObject var gameManager: GameManager
        
        var body: some View {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    showEventHistory = true
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "clock.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                    
                    Text("ХРОНОЛОГИЯ")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    
                    if !gameManager.gameEvents.isEmpty {
                        Text("\(gameManager.gameEvents.count)")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.red)
                            .clipShape(Circle())
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 40)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.purple,
                            Color.purple.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(10)
                .shadow(color: .purple.opacity(0.4), radius: 4, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }
    
    // MARK: - Оверлей хронологии событий
    
    private var eventHistoryOverlay: some View {
        Group {
            if showEventHistory {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showEventHistory = false
                        }
                    }
                
                EventHistoryView(
                    isPresented: $showEventHistory,
                    gameManager: gameManager
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: showEventHistory)
    }
    
    // MARK: - Оверлей подтверждения меню
    
    private var menuConfirmationOverlay: some View {
        Group {
            if showMenuConfirmation {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showMenuConfirmation = false
                        }
                    }
                
                MenuConfirmationView(
                    isPresented: $showMenuConfirmation,
                    gameManager: gameManager
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: showMenuConfirmation)
    }
    
    // MARK: - Остальные оверлеи
    
    // Оверлей карты
    private var cardOverlay: some View {
        Group {
            if gameManager.showingCard, let card = gameManager.currentCard {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .transition(.opacity)
                
                CardView(card: card) {
                    gameManager.closeCard()
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5), value: gameManager.showingCard)
    }
    
    // Оверлей тюрьмы
    private var jailOverlay: some View {
        Group {
            if gameManager.jailOptionsVisible {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                    .transition(.opacity)
                
                JailView(gameManager: gameManager)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5), value: gameManager.jailOptionsVisible)
    }
    
    // Оверлей покупки недвижимости
    private var propertyActionOverlay: some View {
        Group {
            if gameManager.showPropertyAction, let property = gameManager.currentPropertyAction {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                
                PropertyActionView(gameManager: gameManager, property: property)
                    .transition(.scale)
            }
        }
        .animation(.spring(response: 0.5), value: gameManager.showPropertyAction)
    }
    
    // Оверлей управления недвижимостью
    private var propertyManagementOverlay: some View {
        Group {
            if gameManager.showPropertyManagement,
               let _ = gameManager.selectedPropertyForManagement {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                
                PropertyManagementView(gameManager: gameManager)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5), value: gameManager.showPropertyManagement)
    }
    
    // Оверлей легенды владельцев
    private var ownersLegendOverlay: some View {
        Group {
            if showOwnersLegend {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showOwnersLegend = false
                        }
                    }
                
                OwnersLegendView(
                    gameManager: gameManager,
                    isPresented: $showOwnersLegend
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5), value: showOwnersLegend)
    }
}

// MARK: - Окно подтверждения выхода в меню

struct MenuConfirmationView: View {
    @Binding var isPresented: Bool
    @ObservedObject var gameManager: GameManager
    @StateObject private var appState = AppState.shared
    @State private var isClosing = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Иконка
            Image(systemName: "house.fill")
                .font(.system(size: 50))
                .foregroundColor(.blue)
                .padding(.top, 10)
            
            // Заголовок
            Text("Выйти в главное меню?")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            
            // Сообщение с информацией о текущей игре
            VStack(spacing: 8) {
                Text("Текущая игра не будет сохранена.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                if let currentPlayer = gameManager.players.first {
                    Text("Текущий ход: \(currentPlayer.name)")
                        .font(.callout)
                        .foregroundColor(.blue)
                    
                    Text("Баланс: \(currentPlayer.balance)$")
                        .font(.callout)
                        .foregroundColor(.green)
                }
            }
            .padding(.horizontal)
            
            // Кнопки действий
            VStack(spacing: 12) {
                Button(action: {
                    exitToMainMenu()
                }) {
                    HStack {
                        Image(systemName: "house.fill")
                            .font(.system(size: 16))
                        Text("Выйти в меню")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(color: .red.opacity(0.3), radius: 4, x: 0, y: 2)
                }
                
                Button(action: {
                    withAnimation {
                        isPresented = false
                    }
                }) {
                    HStack {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.system(size: 16))
                        Text("Продолжить игру")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
                }
            }
            .padding(.horizontal, 5)
            
            Spacer(minLength: 10)
        }
        .padding(25)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        )
        .scaleEffect(isClosing ? 0.9 : 1.0)
        .opacity(isClosing ? 0.0 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isClosing)
    }
    
    private func exitToMainMenu() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isClosing = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isPresented = false
            appState.currentGameManager = nil
            appState.changeScreen(to: .mainMenu)
        }
    }
}

// MARK: - Панель текущего игрока

struct CurrentPlayerPanel: View {
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        HStack(spacing: 12) {
            // Фишка игрока
            PlayerTokenView(
                player: gameManager.currentPlayer,
                isCurrentPlayer: true
            )
            .scaleEffect(1.3)
            .shadow(radius: 2)
            
            VStack(alignment: .leading, spacing: 4) {
                // Имя и баланс
                HStack {
                    Text(gameManager.currentPlayer.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                    
                    Spacer()
                    
                    Text("\(gameManager.currentPlayer.balance)$")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                }
                
                // Информация о тюрьме
                if gameManager.currentPlayer.isInJail {
                    HStack(spacing: 4) {
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                        
                        Text("ТЮРЬМА (\(gameManager.currentPlayer.jailTurns)/3)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.red)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(6)
                }
                
                // Уведомления о торговле
                if !gameManager.getTradeNotifications(for: gameManager.currentPlayer).isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "bell.badge.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                        
                        Text("Торговля!")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .fontWeight(.medium)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(6)
                }
                
                // Информация о недвижимости игрока
                if !gameManager.currentPlayer.properties.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "building.2.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                        
                        Text("Недвижимость: \(gameManager.currentPlayer.properties.count)")
                            .font(.caption)
                            .foregroundColor(.blue)
                        
                        // Дома/отели
                        let totalHouses = gameManager.currentPlayer.properties.reduce(0) { $0 + $1.houseCount }
                        let totalHotels = gameManager.currentPlayer.properties.filter { $0.hasHotel }.count
                        
                        if totalHouses > 0 || totalHotels > 0 {
                            HStack(spacing: 2) {
                                if totalHouses > 0 {
                                    Image(systemName: "house.fill")
                                        .font(.caption2)
                                        .foregroundColor(.green)
                                }
                                
                                if totalHotels > 0 {
                                    Image(systemName: "building.fill")
                                        .font(.caption2)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(6)
                }
                
                // Текущая клетка
                Text("Клетка: \(gameManager.getCurrentSpaceName())")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
        )
    }
}

// MARK: - Окно покупки недвижимости

struct PropertyActionView: View {
    @ObservedObject var gameManager: GameManager
    let property: Property
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("ПОКУПКА НЕДВИЖИМОСТИ")
                .font(.headline)
                .foregroundColor(.blue)
            
            VStack(spacing: 12) {
                Text(property.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        InfoRow(title: "Цена:", value: "\(property.purchasePrice)$")
                        InfoRow(title: "Залог:", value: "\(property.mortgageValue)$")
                        InfoRow(title: "Группа:", value: "\(property.group.displayName)")
                        
                        if let buildingCost = property.buildingCost {
                            InfoRow(title: "Стоимость дома:", value: "\(buildingCost)$")
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Аренда:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        ForEach(0..<min(3, property.rent.count), id: \.self) { index in
                            HStack {
                                if index == 0 {
                                    Text("Без домов:")
                                        .font(.caption)
                                } else {
                                    Text("С \(index) домом:")
                                        .font(.caption)
                                }
                                Spacer()
                                Text("\(property.rent[index])$")
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            
            HStack(spacing: 15) {
                Button(action: {
                    gameManager.buyProperty(property)
                    dismiss()
                }) {
                    Text("Купить")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.green)
                        .cornerRadius(10)
                }
                .disabled(!gameManager.currentPlayer.canAfford(property.purchasePrice))
                
                Button(action: {
                    gameManager.skipBuyingProperty()
                    dismiss()
                }) {
                    Text("Пропустить")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.orange)
                        .cornerRadius(10)
                }
            }
            
            if !gameManager.currentPlayer.canAfford(property.purchasePrice) {
                Text("Недостаточно денег!")
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.top, 5)
            }
        }
        .padding(25)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        )
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Легенда владельцев

struct OwnersLegendView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Заголовок
            HStack {
                Image(systemName: "building.2.fill")
                    .foregroundColor(.blue)
                
                Text("ВЛАДЕЛЬЦЫ НЕДВИЖИМОСТИ")
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Spacer()
                
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .font(.title2)
                }
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            
            ScrollView {
                VStack(spacing: 15) {
                    ForEach(gameManager.players) { player in
                        playerLegend(for: player)
                    }
                    
                    // Сводная информация
                    summaryView
                }
                .padding()
            }
            
            // Кнопка закрытия
            Button("Закрыть") {
                isPresented = false
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .cornerRadius(15)
            .padding()
        }
        .frame(width: 340, height: 500)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    private func playerLegend(for player: Player) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Заголовок игрока
            HStack {
                PlayerTokenView(player: player, isCurrentPlayer: player.id == gameManager.currentPlayer.id)
                    .scaleEffect(1.2)
                
                Text(player.name)
                    .font(.headline)
                    .foregroundColor(player.playerColor)
                
                Spacer()
                
                Text("\(player.properties.count)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                +
                Text(" объектов")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            // Список недвижимости игрока
            if player.properties.isEmpty {
                Text("Нет недвижимости")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .italic()
                    .padding(.leading, 30)
            } else {
                // Группируем по цветам
                let groups = Dictionary(grouping: player.properties) { $0.group }
                
                ForEach(PropertyGroup.allCases, id: \.self) { group in
                    if let properties = groups[group], !properties.isEmpty {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(group.displayName)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                                .padding(.leading, 30)
                            
                            ForEach(properties) { property in
                                HStack {
                                    Circle()
                                        .fill(player.playerColor)
                                        .frame(width: 6, height: 6)
                                    
                                    Text(property.name)
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    // Дома/отели
                                    if property.houseCount > 0 || property.hasHotel {
                                        HStack(spacing: 2) {
                                            if property.hasHotel {
                                                Image(systemName: "building.fill")
                                                    .font(.caption2)
                                                    .foregroundColor(.red)
                                            } else if property.houseCount > 0 {
                                                Image(systemName: "house.fill")
                                                    .font(.caption2)
                                                    .foregroundColor(.green)
                                                Text("\(property.houseCount)")
                                                    .font(.caption2)
                                                    .foregroundColor(.green)
                                            }
                                        }
                                    }
                                    
                                    // Залог
                                    if property.isMortgaged {
                                        Text("Залог")
                                            .font(.caption2)
                                            .foregroundColor(.red)
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.1))
                                            .cornerRadius(3)
                                    }
                                }
                                .padding(.leading, 40)
                            }
                        }
                    }
                }
            }
            
            // Общая стоимость
            let totalValue = player.properties.reduce(0) { $0 + $1.purchasePrice }
            if totalValue > 0 {
                HStack {
                    Spacer()
                    Text("Стоимость: \(totalValue)$")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 5)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private var summaryView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Сводная информация")
                .font(.headline)
                .foregroundColor(.blue)
                .padding(.bottom, 5)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Всего недвижимости:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(gameManager.board.compactMap { $0 as? Property }.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                VStack(alignment: .leading) {
                    Text("Свободно:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(gameManager.board.compactMap { $0 as? Property }.filter { $0.owner == nil }.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(alignment: .leading) {
                    Text("Домов/отелей:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    let totalHouses = gameManager.players.reduce(0) { $0 + $1.properties.reduce(0) { $1.houseCount } }
                    let totalHotels = gameManager.players.reduce(0) { $0 + $1.properties.filter { $0.hasHotel }.count }
                    Text("\(totalHouses)/\(totalHotels)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
