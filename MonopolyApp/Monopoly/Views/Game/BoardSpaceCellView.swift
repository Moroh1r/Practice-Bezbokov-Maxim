//
//  BoardSpaceCellView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct BoardSpaceCellView: View {
    let space: BoardSpace
    let isCorner: Bool
    let gameManager: GameManager? // Добавляем для получения информации об игроках
    
    init(space: BoardSpace, isCorner: Bool, gameManager: GameManager? = nil) {
        self.space = space
        self.isCorner = isCorner
        self.gameManager = gameManager
    }
    
    var body: some View {
        ZStack {
            // Фон клетки
            if isCorner {
                // Угловые клетки
                Rectangle()
                    .fill(cornerCellColor)
                    .overlay(
                        Rectangle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            } else {
                // Обычные клетки
                RoundedRectangle(cornerRadius: 3)
                    .fill(regularCellColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(regularBorderColor, lineWidth: 1)
                    )
                
                // Градиент для недвижимости с владельцем
                if let property = space as? Property,
                   let owner = property.owner {
                    ownerOverlay(for: owner)
                }
            }
            
            // Содержимое клетки
            VStack(spacing: 2) {
                Text(cellTitle)
                    .font(.system(size: isCorner ? 9 : 7, weight: isCorner ? .bold : .medium))
                    .multilineTextAlignment(.center)
                    .foregroundColor(textColor)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, 2)
                
                // Дополнительная информация
                if !isCorner {
                    additionalInfoView
                }
            }
            .padding(2)
        }
    }
    
    // MARK: - Владелец недвижимости (градиентная заливка)
    private func ownerOverlay(for owner: Player) -> some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        owner.playerColor.opacity(0.3),
                        owner.playerColor.opacity(0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
    
    private var additionalInfoView: some View {
        Group {
            if let property = space as? Property {
                // Для недвижимости
                VStack(spacing: 1) {
                    // Владелец (крупная иконка)
                    if let owner = property.owner {
                        HStack(spacing: 2) {
                            Image(systemName: owner.playerIcon)
                                .font(.system(size: 6))
                                .foregroundColor(owner.playerColor)
                            
                            if let gameManager = gameManager,
                               gameManager.currentPlayer.id == owner.id {
                                // Подсветка текущего игрока
                                Circle()
                                    .fill(Color.yellow)
                                    .frame(width: 4, height: 4)
                            }
                        }
                    }
                    
                    // Цена покупки (если свободна)
                    if property.owner == nil {
                        Text("\(property.purchasePrice)$")
                            .font(.system(size: 5))
                            .foregroundColor(.green)
                            .fontWeight(.bold)
                    }
                    
                    // Дома и отели
                    if property.houseCount > 0 || property.hasHotel {
                        HStack(spacing: 1) {
                            // Дома (максимум 4)
                            ForEach(0..<min(property.houseCount, 4), id: \.self) { _ in
                                Rectangle()
                                    .fill(Color.green)
                                    .frame(width: 3, height: 4)
                                    .cornerRadius(1)
                            }
                            
                            // Отель
                            if property.hasHotel {
                                Rectangle()
                                    .fill(Color.red)
                                    .frame(width: 6, height: 6)
                                    .cornerRadius(2)
                            }
                        }
                    }
                    
                    // Залог
                    if property.isMortgaged {
                        Text("Залог")
                            .font(.system(size: 4))
                            .foregroundColor(.red)
                    }
                }
            } else if let actionSpace = space as? ActionSpace {
                // Для специальных клеток
                switch actionSpace.actionType {
                case .chance:
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.orange)
                case .communityChest:
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.blue)
                default:
                    EmptyView()
                }
            }
        }
    }
    
    // MARK: - Вычисляемые свойства
    
    private var cellTitle: String {
        // Сокращаем длинные названия для лучшего отображения
        let name = space.name
        
        switch name {
        case "БЕСПЛАТНАЯ СТОЯНКА":
            return "БЕСПЛ. СТОЯНКА"
        case "ОТПРАВЛЯЙТЕСЬ В ТЮРЬМУ":
            return "В ТЮРЬМУ"
        case "НАЛОГ НА ДОХОД":
            return "НАЛОГ"
        case "НАЛОГ НА РОСКОШЬ":
            return "РОСКОШЬ"
        default:
            // Сокращаем "Улица" для экономии места
            if name.contains("Улица") && name.count > 8 {
                return name.replacingOccurrences(of: "Улица", with: "Ул.")
            }
            return name
        }
    }
    
    private var cornerCellColor: Color {
        guard let actionSpace = space as? ActionSpace else { return Color.gray }
        
        switch actionSpace.actionType {
        case .go: return Color.green
        case .jail: return Color.gray.opacity(0.8)
        case .goToJail: return Color.red.opacity(0.8)
        case .freeParking: return Color.blue.opacity(0.8)
        default: return Color.gray
        }
    }
    
    private var regularCellColor: Color {
        if let property = space as? Property {
            return colorForPropertyGroup(property.group)
        } else if let actionSpace = space as? ActionSpace {
            switch actionSpace.actionType {
            case .communityChest: return Color.yellow.opacity(0.3)
            case .chance: return Color.orange.opacity(0.3)
            case .incomeTax, .luxuryTax: return Color.white
            default: return Color.white
            }
        }
        return Color.white
    }
    
    private func colorForPropertyGroup(_ group: PropertyGroup) -> Color {
        switch group {
        case .brown: return Color(red: 0.65, green: 0.45, blue: 0.25)
        case .lightBlue: return Color.cyan.opacity(0.4)
        case .pink: return Color.pink.opacity(0.4)
        case .orange: return Color.orange.opacity(0.4)
        case .red: return Color.red.opacity(0.4)
        case .yellow: return Color.yellow.opacity(0.5)
        case .green: return Color.green.opacity(0.4)
        case .darkBlue: return Color.blue.opacity(0.5)
        case .railroad: return Color.gray.opacity(0.3)
        case .utility: return Color.gray.opacity(0.4)
        }
    }
    
    private var regularBorderColor: Color {
        if let property = space as? Property {
            return borderColorForPropertyGroup(property.group)
        }
        return Color.black.opacity(0.3)
    }
    
    private func borderColorForPropertyGroup(_ group: PropertyGroup) -> Color {
        switch group {
        case .brown: return Color.brown
        case .lightBlue: return Color.cyan
        case .pink: return Color.pink
        case .orange: return Color.orange
        case .red: return Color.red
        case .yellow: return Color.yellow
        case .green: return Color.green
        case .darkBlue: return Color.blue
        case .railroad: return Color.black
        case .utility: return Color.gray
        }
    }
    
    private var textColor: Color {
        if isCorner {
            return .white
        }
        
        if let property = space as? Property {
            switch property.group {
            case .yellow: return .black
            default: return .black
            }
        }
        return .black
    }
}
