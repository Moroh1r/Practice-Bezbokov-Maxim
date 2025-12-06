//
//  ControlPanelView.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import SwiftUI

struct ControlPanelView: View {
    @ObservedObject var gameManager: GameManager
    @StateObject private var appState = AppState.shared
    @State private var showTradeView = false
    @State private var showPropertyInfo = false
    @State private var showTradeNotifications = false
    @State private var showPlayerProperties = false
    
    var body: some View {
        VStack(spacing: 15) {
            // Статус игры
            Text(gameStateText)
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.bottom, 5)
            
            // Основные действия
            HStack(spacing: 12) {
                CP_ActionButton(
                    title: "Бросить",
                    icon: "dice.fill",
                    color: .blue,
                    disabled: gameManager.isRollingDice || (gameManager.currentPlayer.isInJail && gameManager.currentPlayer.jailTurns >= 3),
                    action: { gameManager.rollDice() }
                )
                
                CP_ActionButton(
                    title: "Купить",
                    icon: "cart.fill",
                    color: .green,
                    disabled: !canBuyProperty,
                    action: {
                        if let property = currentPropertyOnSpace {
                            gameManager.buyProperty(property)
                        }
                    }
                )
                
                CP_ActionButton(
                    title: "Ход",
                    icon: "arrow.forward",
                    color: .orange,
                    disabled: gameManager.isRollingDice,
                    action: { gameManager.endTurn() }
                )
            }
            
            // Дополнительные действия
            HStack(spacing: 12) {
                // Торговля
                CP_SecondaryButton(
                    title: "Торговля",
                    icon: gameManager.getTradeNotifications(for: gameManager.currentPlayer).isEmpty ?
                          "arrow.left.arrow.right" : "bell.badge.fill",
                    action: {
                        if !gameManager.getTradeNotifications(for: gameManager.currentPlayer).isEmpty {
                            showTradeNotifications = true
                        } else {
                            showTradeView = true
                        }
                    }
                )
                
                // Управление недвижимостью (строительство домов)
                CP_SecondaryButton(
                    title: "Управление",
                    icon: "wrench.and.screwdriver.fill",
                    action: {
                        // Открываем меню управления для текущей клетки
                        if let space = gameManager.board[gameManager.currentPlayer.position] as? Property {
                            gameManager.openPropertyManagement(for: space)
                        }
                    }
                )
                .disabled(!(gameManager.board[gameManager.currentPlayer.position] is Property))
                
                // Мои объекты
                CP_SecondaryButton(
                    title: "Объекты",
                    icon: "building.2.fill",
                    action: {
                        showPlayerProperties = true
                    }
                )
                .disabled(gameManager.currentPlayer.properties.isEmpty)
                
                // Инфо
                CP_SecondaryButton(
                    title: "Инфо",
                    icon: "info.circle",
                    action: {
                        showPropertyInfo = true
                    }
                )
                .disabled(currentPropertyOnSpace == nil)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
        .sheet(isPresented: $showTradeView) {
            TradeView(gameManager: gameManager)
        }
        .sheet(isPresented: $showPropertyInfo) {
            if let property = currentPropertyOnSpace {
                PropertyInfoSheetView(property: property)
            }
        }
        .sheet(isPresented: $showPlayerProperties) {
            PlayerPropertiesSheetView(
                gameManager: gameManager,
                player: gameManager.currentPlayer
            )
        }
        .overlay(
            Group {
                if showTradeNotifications {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                    
                    TradeNotificationView(
                        gameManager: gameManager,
                        isPresented: $showTradeNotifications
                    )
                }
            }
        )
    }
    
    private var gameStateText: String {
        if gameManager.currentPlayer.isInJail {
            return "\(gameManager.currentPlayer.name) в тюрьме (\(gameManager.currentPlayer.jailTurns)/3)"
        } else if gameManager.isRollingDice {
            return "Бросаем кубики..."
        } else {
            return "Ход: \(gameManager.currentPlayer.name)"
        }
    }
    
    private var currentPropertyOnSpace: Property? {
        let position = gameManager.currentPlayer.position
        guard position < gameManager.board.count else { return nil }
        return gameManager.board[position] as? Property
    }
    
    private var canBuyProperty: Bool {
        guard let property = currentPropertyOnSpace else {
            return false
        }
        return property.owner == nil &&
               gameManager.currentPlayer.canAfford(property.purchasePrice) &&
               !gameManager.currentPlayer.isInJail
    }
}

// MARK: - Кнопки (с уникальными именами чтобы избежать конфликтов)

struct CP_ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let disabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title2)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            .foregroundColor(disabled ? .gray : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(disabled ? Color.gray.opacity(0.3) : color)
            .cornerRadius(12)
        }
        .disabled(disabled)
    }
}

struct CP_SecondaryButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(10)
        }
    }
}

// MARK: - Вспомогательные View для sheet'ов

struct PropertyInfoSheetView: View {
    let property: Property
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Заголовок
                    Text(property.name)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top)
                    
                    // Основная информация
                    VStack(alignment: .leading, spacing: 12) {
                        CP_InfoRow(title: "Цветовая группа:", value: property.group.displayName)
                        CP_InfoRow(title: "Цена покупки:", value: "\(property.purchasePrice)$")
                        CP_InfoRow(title: "Залоговая стоимость:", value: "\(property.mortgageValue)$")
                        
                        if let buildingCost = property.buildingCost {
                            CP_InfoRow(title: "Стоимость дома/отеля:", value: "\(buildingCost)$")
                        }
                        
                        if let owner = property.owner {
                            CP_InfoRow(title: "Владелец:", value: owner.name)
                        } else {
                            CP_InfoRow(title: "Статус:", value: "Свободна")
                                .foregroundColor(.green)
                        }
                        
                        // Статус залога
                        if property.isMortgaged {
                            CP_InfoRow(title: "Статус залога:", value: "В залоге")
                                .foregroundColor(.orange)
                        }
                        
                        // Дома/отели
                        if property.houseCount > 0 || property.hasHotel {
                            if property.hasHotel {
                                CP_InfoRow(title: "Улучшения:", value: "Отель")
                                    .foregroundColor(.red)
                            } else {
                                CP_InfoRow(title: "Улучшения:", value: "\(property.houseCount) дом(а)")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    
                    // Арендная плата
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Арендная плата")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        ForEach(0..<property.rent.count, id: \.self) { index in
                            HStack {
                                if index == 0 {
                                    Text("Без домов:")
                                        .foregroundColor(.secondary)
                                } else if index == 5 {
                                    Text("С отелем:")
                                        .foregroundColor(.secondary)
                                } else {
                                    Text("С \(index) домом(ами):")
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("\(property.rent[index])$")
                                    .fontWeight(.medium)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    
                    // Текущая аренда
                    if property.owner != nil {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Текущая аренда")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Text("Сейчас:")
                                Spacer()
                                Text("\(property.currentRent)$")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Информация")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct CP_InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct PlayerPropertiesSheetView: View {
    @ObservedObject var gameManager: GameManager
    let player: Player
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            if player.properties.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "building.2.crop.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("У игрока нет недвижимости")
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    Button("Закрыть") {
                        dismiss()
                    }
                    .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            } else {
                List {
                    // Группируем по цветам
                    let groups = Dictionary(grouping: player.properties) { $0.group }
                    
                    ForEach(PropertyGroup.allCases, id: \.self) { group in
                        if let properties = groups[group], !properties.isEmpty {
                            Section(header: Text(group.displayName)) {
                                ForEach(properties) { property in
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text(property.name)
                                                .font(.headline)
                                            
                                            Spacer()
                                            
                                            // Статус залога
                                            if property.isMortgaged {
                                                Text("Залог")
                                                    .font(.caption)
                                                    .foregroundColor(.red)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Color.red.opacity(0.1))
                                                    .cornerRadius(4)
                                            }
                                        }
                                        
                                        // Информация о домах/отелях
                                        if property.canBuildHouses {
                                            HStack {
                                                if property.hasHotel {
                                                    HStack(spacing: 4) {
                                                        Image(systemName: "building.fill")
                                                            .foregroundColor(.red)
                                                        Text("Отель")
                                                            .font(.caption)
                                                            .foregroundColor(.red)
                                                    }
                                                } else if property.houseCount > 0 {
                                                    HStack(spacing: 2) {
                                                        Image(systemName: "house.fill")
                                                            .foregroundColor(.green)
                                                        Text("\(property.houseCount) дом(а)")
                                                            .font(.caption)
                                                            .foregroundColor(.green)
                                                    }
                                                }
                                                
                                                Spacer()
                                                
                                                // Кнопка управления
                                                if property.owner?.id == gameManager.currentPlayer.id {
                                                    Button("Управлять") {
                                                        gameManager.openPropertyManagement(for: property)
                                                        dismiss()
                                                    }
                                                    .font(.caption)
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 4)
                                                    .background(Color.blue.opacity(0.1))
                                                    .foregroundColor(.blue)
                                                    .cornerRadius(6)
                                                }
                                            }
                                        }
                                        
                                        // Арендная плата
                                        Text("Аренда: \(property.currentRent)$")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                }
                .listStyle(InsetGroupedListStyle())
                .navigationTitle("Недвижимости \(player.name)")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Готово") {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
