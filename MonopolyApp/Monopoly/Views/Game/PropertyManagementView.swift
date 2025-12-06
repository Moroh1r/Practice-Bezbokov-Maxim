//
//  PropertyManagementView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct PropertyManagementView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    
    private var property: Property? {
        gameManager.selectedPropertyForManagement
    }
    
    private var currentPlayer: Player {
        gameManager.currentPlayer
    }
    
    private var isOwner: Bool {
        guard let property = property,
              let owner = property.owner else {
            return false
        }
        return owner.id == currentPlayer.id
    }
    
    var body: some View {
        ZStack {
            // Полупрозрачный фон
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    closeWithAnimation()
                }
            
            // Основное окно
            if let property = property {
                propertyManagementContent(for: property)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: property != nil)
    }
    
    // MARK: - Основное содержимое
    @ViewBuilder
    private func propertyManagementContent(for property: Property) -> some View {
        VStack(spacing: 0) {
            // Заголовок
            headerView(for: property)
            
            // Информация о недвижимости
            propertyInfoView(for: property)
            
            // Управление домами/отелями
            if isOwner && property.canBuildHouses {
                houseManagementView(for: property)
            } else if isOwner && !property.canBuildHouses {
                nonBuildablePropertyView(for: property)
            }
            
            // Управление залогом
            if isOwner {
                mortgageManagementView(for: property)
            }
            
            // Кнопка закрытия
            closeButton
        }
        .frame(width: 340)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    // MARK: - Компоненты
    private func headerView(for property: Property) -> some View {
        HStack {
            Text("Управление недвижимостью")
                .font(.headline)
                .foregroundColor(.blue)
            
            Spacer()
        }
        .padding()
        .background(Color.blue.opacity(0.1))
    }
    
    private func propertyInfoView(for property: Property) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(property.name)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            
            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 8) {
                GridRow {
                    Text("Цвет:")
                        .foregroundColor(.secondary)
                    Text(property.group.displayName)
                        .fontWeight(.medium)
                }
                
                GridRow {
                    Text("Владелец:")
                        .foregroundColor(.secondary)
                    if let owner = property.owner {
                        HStack {
                            PlayerTokenView(
                                player: owner,
                                isCurrentPlayer: owner.id == gameManager.currentPlayer.id
                            )
                            .scaleEffect(0.8)
                            Text(owner.name)
                                .fontWeight(.medium)
                                .foregroundColor(owner.id == currentPlayer.id ? .blue : .primary)
                        }
                    } else {
                        Text("Свободна")
                            .fontWeight(.medium)
                            .foregroundColor(.green)
                    }
                }
                
                GridRow {
                    Text("Цена покупки:")
                        .foregroundColor(.secondary)
                    Text("\(property.purchasePrice)$")
                        .fontWeight(.medium)
                }
                
                if let buildingCost = property.buildingCost {
                    GridRow {
                        Text("Стоимость дома:")
                            .foregroundColor(.secondary)
                        Text("\(buildingCost)$")
                            .fontWeight(.medium)
                    }
                }
                
                GridRow {
                    Text("Текущая аренда:")
                        .foregroundColor(.secondary)
                    Text("\(property.currentRent)$")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                
                // Статус недвижимости
                if property.isMortgaged {
                    GridRow {
                        Text("Статус:")
                            .foregroundColor(.secondary)
                        Text("В ЗАЛОГЕ")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
                
                // Дома/отели
                if property.houseCount > 0 || property.hasHotel {
                    GridRow {
                        Text("Улучшения:")
                            .foregroundColor(.secondary)
                        HStack(spacing: 4) {
                            if property.hasHotel {
                                Image(systemName: "building.fill")
                                    .foregroundColor(.red)
                                Text("Отель")
                                    .fontWeight(.medium)
                                    .foregroundColor(.red)
                            } else {
                                Image(systemName: "house.fill")
                                    .foregroundColor(.green)
                                Text("\(property.houseCount) дом(а)")
                                    .fontWeight(.medium)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
    
    private func nonBuildablePropertyView(for property: Property) -> some View {
        VStack(spacing: 10) {
            Text("🚫 Управление домами недоступно")
                .font(.headline)
                .foregroundColor(.orange)
            
            if property.group == .railroad || property.group == .utility {
                Text("Железные дороги и коммунальные предприятия не поддерживают строительство домов")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            } else if property.isMortgaged {
                Text("Недвижимость в залоге. Сначала выкупите её.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private func houseManagementView(for property: Property) -> some View {
        VStack(spacing: 15) {
            Text("Управление домами")
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            
            // Строительство дома
            if gameManager.canBuildHouse(on: property) {
                ActionButton(
                    title: "Построить дом",
                    subtitle: "Стоимость: \(property.buildingCost!)$",
                    icon: "house.fill",
                    color: .green,
                    disabled: false,
                    action: {
                        let success = gameManager.buildHouse(on: property)
                        if success {
                            closeWithAnimation()
                        }
                    }
                )
                .padding(.horizontal)
            } else {
                ActionButton(
                    title: "Построить дом",
                    subtitle: "Недоступно",
                    icon: "house.slash.fill",
                    color: .gray,
                    disabled: true,
                    action: {}
                )
                .padding(.horizontal)
            }
            
            // Строительство отеля
            if gameManager.canBuildHotel(on: property) {
                ActionButton(
                    title: "Построить отель",
                    subtitle: "Стоимость: \(property.buildingCost!)$",
                    icon: "building.fill",
                    color: .blue,
                    disabled: false,
                    action: {
                        let success = gameManager.buildHotel(on: property)
                        if success {
                            closeWithAnimation()
                        }
                    }
                )
                .padding(.horizontal)
            } else if property.canBuildHotel {
                ActionButton(
                    title: "Построить отель",
                    subtitle: "Нужно 4 дома",
                    icon: "building.slash.fill",
                    color: .gray,
                    disabled: true,
                    action: {}
                )
                .padding(.horizontal)
            }
            
            // Продажа дома
            if property.canSellHouse && gameManager.hasUniformHouseDistribution(in: property.group, for: property) {
                ActionButton(
                    title: "Продать дом",
                    subtitle: "Получите: \(property.houseSellPrice)$",
                    icon: "house.lodge.fill",
                    color: .orange,
                    disabled: false,
                    action: {
                        let success = gameManager.sellHouse(from: property)
                        if success {
                            closeWithAnimation()
                        }
                    }
                )
                .padding(.horizontal)
            }
            
            // Продажа отеля
            if property.canSellHotel {
                ActionButton(
                    title: "Продать отель",
                    subtitle: "Получите: \(property.hotelSellPrice)$",
                    icon: "building.2.fill",
                    color: .red,
                    disabled: false,
                    action: {
                        let success = gameManager.sellHotel(from: property)
                        if success {
                            closeWithAnimation()
                        }
                    }
                )
                .padding(.horizontal)
            }
            
            // Предупреждения
            if isOwner && !gameManager.ownsAllPropertiesInGroup(property.group, player: currentPlayer) && property.group != .utility && property.group != .railroad {
                warningView(
                    text: "Для строительства нужно владеть всеми недвижимостями в группе \(property.group.displayName)"
                )
            }
            
            if isOwner && !gameManager.hasUniformHouseDistribution(in: property.group, for: property) {
                warningView(
                    text: "Дома должны строиться равномерно. Разница не более 1 дома между недвижимостями в группе."
                )
            }
        }
        .padding(.vertical)
    }
    
    private func mortgageManagementView(for property: Property) -> some View {
        VStack(spacing: 15) {
            Text("Управление залогом")
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
            
            if !property.isMortgaged && property.houseCount == 0 && !property.hasHotel {
                ActionButton(
                    title: "Заложить недвижимость",
                    subtitle: "Получите: \(property.mortgageValue)$",
                    icon: "banknote.fill",
                    color: .purple,
                    disabled: false,
                    action: {
                        let success = gameManager.mortgageProperty(property)
                        if success {
                            closeWithAnimation()
                        }
                    }
                )
                .padding(.horizontal)
            } else if !property.isMortgaged && (property.houseCount > 0 || property.hasHotel) {
                ActionButton(
                    title: "Заложить недвижимость",
                    subtitle: "Сначала продайте дома/отель",
                    icon: "banknote.slash.fill",
                    color: .gray,
                    disabled: true,
                    action: {}
                )
                .padding(.horizontal)
            }
            
            if property.isMortgaged {
                let unmortgageCost = property.mortgageValue * 110 / 100
                ActionButton(
                    title: "Выкупить из залога",
                    subtitle: "Стоимость: \(unmortgageCost)$ (+10%)",
                    icon: "dollarsign.circle.fill",
                    color: .green,
                    disabled: !currentPlayer.canAfford(unmortgageCost),
                    action: {
                        let success = gameManager.unmortgageProperty(property)
                        if success {
                            closeWithAnimation()
                        }
                    }
                )
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
    }
    
    private var closeButton: some View {
        Button("Закрыть") {
            closeWithAnimation()
        }
        .font(.headline)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.blue)
        .cornerRadius(15)
        .padding()
    }
    
    private func warningView(text: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.orange)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(10)
        .padding(.horizontal)
    }
    
    // MARK: - Вспомогательные методы
    private func closeWithAnimation() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            gameManager.closePropertyManagement()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            gameManager.selectedPropertyForManagement = nil
            gameManager.showPropertyManagement = false
            dismiss()
        }
    }
}

// MARK: - Компоненты
struct ActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let disabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(disabled ? .gray : color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(disabled ? .gray : .primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(disabled ? .gray : .secondary)
                }
                
                Spacer()
                
                if disabled {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(disabled ? Color.gray.opacity(0.1) : Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(disabled ? Color.gray.opacity(0.3) : color.opacity(0.3), lineWidth: 1)
            )
        }
        .disabled(disabled)
    }
}

// MARK: - Preview
struct PropertyManagementView_Previews: PreviewProvider {
    static var previews: some View {
        let player = Player(name: "Тестовый игрок", token: .car, balance: 1500)
        let property = Property(name: "Старая дорога", position: 1, price: 60,
                               rent: [2, 10, 30, 90, 160, 250],
                               group: .brown, buildingCost: 50)
        property.setOwner(player)
        
        let gameManager = GameManager(players: [player])
        gameManager.selectedPropertyForManagement = property
        
        return PropertyManagementView(gameManager: gameManager)
    }
}
