//
//  PlayersView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct PlayersView: View {
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        GeometryReader { geometry in
            let boardSize = min(geometry.size.width, geometry.size.height)
            let cellSize = boardSize / 11
            let offset = cellSize / 2
            
            ForEach(gameManager.players) { player in
                PlayerTokenView(
                    player: player,
                    isCurrentPlayer: player.id == gameManager.currentPlayer.id
                )
                .scaleEffect(1.3)
                .position(
                    calculatePlayerPosition(
                        player: player,
                        boardSize: boardSize,
                        cellSize: cellSize,
                        offset: offset
                    )
                )
                .animation(.easeInOut(duration: 0.5), value: player.position)
            }
        }
    }
    
    private func calculatePlayerPosition(
        player: Player,
        boardSize: CGFloat,
        cellSize: CGFloat,
        offset: CGFloat
    ) -> CGPoint {
        let index = player.position
        
        // Определяем порядок игрока на клетке
        let playersOnSameCell = gameManager.players.filter { $0.position == index }
        let playerOrder = playersOnSameCell.firstIndex { $0.id == player.id } ?? 0
        
        // Смещение для нескольких игроков на одной клетке
        let diagonalOffset = CGFloat(playerOrder) * 8
        
        // УГЛОВЫЕ КЛЕТКИ
        switch index {
        case 0:  // Старт - левый нижний угол
            return CGPoint(
                x: offset + diagonalOffset,
                y: boardSize - offset - diagonalOffset
            )
            
        case 10: // Тюрьма - правый нижний угол
            return CGPoint(
                x: boardSize - offset - diagonalOffset,
                y: boardSize - offset - diagonalOffset
            )
            
        case 20: // Бесплатная стоянка - правый верхний угол
            return CGPoint(
                x: boardSize - offset - diagonalOffset,
                y: offset + diagonalOffset
            )
            
        case 30: // Отправляйтесь в тюрьму - левый верхний угол
            return CGPoint(
                x: offset + diagonalOffset,
                y: offset + diagonalOffset
            )
            
        default:
            break
        }
        
        // НИЖНЯЯ СТОРОНА (1-9): движение ВПРАВО от Старта к Тюрьме
        if (1...9).contains(index) {
            // Распределяем 9 клеток на 9 промежутков между углами
            // Клетка 1: первый промежуток после угла 0
            // Клетка 9: последний промежуток перед углом 10
            let x = CGFloat(index) * cellSize + offset
            let y = boardSize - offset - diagonalOffset
            return CGPoint(x: x, y: y)
        }
        
        // ПРАВАЯ СТОРОНА (11-19): движение ВВЕРХ от Тюрьмы к Бесплатной стоянке
        if (11...19).contains(index) {
            let position = index - 10 // 1-9 (11→1, 12→2, ..., 19→9)
            let x = boardSize - offset - diagonalOffset
            let y = boardSize - CGFloat(position) * cellSize - offset
            return CGPoint(x: x, y: y)
        }
        
        // ВЕРХНЯЯ СТОРОНА (21-29): движение ВЛЕВО от Бесплатной стоянки к "Отправляйтесь в тюрьму"
        if (21...29).contains(index) {
            let position = index - 20 // 1-9 (21→1, 22→2, ..., 29→9)
            let x = boardSize - CGFloat(position) * cellSize - offset
            let y = offset + diagonalOffset
            return CGPoint(x: x, y: y)
        }
        
        // ЛЕВАЯ СТОРОНА (31-39): движение ВНИЗ от "Отправляйтесь в тюрьму" к Старту
        // Гарантированно 31-39, т.к. мы обработали другие случаи
        let position = index - 30 // 1-9 (31→1, 32→2, ..., 39→9)
        let x = offset + diagonalOffset
        let y = CGFloat(position) * cellSize + offset
        return CGPoint(x: x, y: y)
    }
}

// Предварительный просмотр для разработки
struct PlayersView_Previews: PreviewProvider {
    static var previews: some View {
        // Создаем тестовых игроков для предпросмотра
        let players = [
            Player(name: "Игрок 1", token: .car, balance: 1500),
            Player(name: "Игрок 2", token: .dog, balance: 1500),
            Player(name: "Игрок 3", token: .hat, balance: 1500)
        ]
        
        // Устанавливаем разные позиции для теста
        players[0].position = 0  // Старт
        players[1].position = 5  // Вокзал 1
        players[2].position = 10 // Тюрьма
        
        let gameManager = GameManager(players: players)
        
        return ZStack {
            Color.gray.opacity(0.3)
                .ignoresSafeArea()
            
            PlayersView(gameManager: gameManager)
                .frame(width: 350, height: 350)
                .border(Color.blue, width: 1)
        }
    }
}
