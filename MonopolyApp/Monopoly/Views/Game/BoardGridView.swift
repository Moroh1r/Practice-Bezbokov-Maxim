//
//  BoardGridView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct BoardGridView: View {
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        GeometryReader { geometry in
            let boardSize = min(geometry.size.width, geometry.size.height)
            
            // На каждой стороне 11 клеток: 2 угловых + 9 обычных
            // Всего 40 клеток по периметру
            let cellsPerSide = 11
            let cellSize = boardSize / CGFloat(cellsPerSide)
            
            ZStack {

                ForEach(0..<gameManager.board.count, id: \.self) { index in
                    let space = gameManager.board[index]
                    let isCornerCell = isCornerCell(index)
                    
                    BoardSpaceCellView(
                        space: space,
                        isCorner: isCornerCell,
                        gameManager: gameManager // Передаем gameManager
                    )
                    .frame(width: cellSize, height: cellSize)
                    .position(
                        calculateCellPosition(
                            index: index,
                            boardSize: boardSize,
                            cellSize: cellSize
                        )
                    )
                }
            }
            .frame(width: boardSize, height: boardSize)
        }
    }
    
    /// Проверяет, является ли клетка угловой
    private func isCornerCell(_ index: Int) -> Bool {
        return index == 0 || index == 10 || index == 20 || index == 30
    }
    
    /// Расчет позиции клетки на доске
    private func calculateCellPosition(index: Int, boardSize: CGFloat, cellSize: CGFloat) -> CGPoint {
        let offset = cellSize / 2
        
        // УГЛОВЫЕ КЛЕТКИ
        switch index {
        case 0:  // Старт - левый нижний угол
            return CGPoint(x: offset, y: boardSize - offset)
            
        case 10: // Тюрьма - правый нижний угол
            return CGPoint(x: boardSize - offset, y: boardSize - offset)
            
        case 20: // Бесплатная стоянка - правый верхний угол
            return CGPoint(x: boardSize - offset, y: offset)
            
        case 30: // Отправляйтесь в тюрьму - левый верхний угол
            return CGPoint(x: offset, y: offset)
            
        default:
            break
        }
        
        // НИЖНЯЯ СТОРОНА (1-9): движение ВПРАВО от Старта к Тюрьме
        if (1...9).contains(index) {
            let x = CGFloat(index) * cellSize + offset
            let y = boardSize - offset
            return CGPoint(x: x, y: y)
        }
        
        // ПРАВАЯ СТОРОНА (11-19): движение ВВЕРХ от Тюрьмы к Бесплатной стоянке
        if (11...19).contains(index) {
            let position = index - 10 // 1-9 (11→1, 12→2, ..., 19→9)
            let x = boardSize - offset
            let y = boardSize - CGFloat(position) * cellSize - offset
            return CGPoint(x: x, y: y)
        }
        
        // ВЕРХНЯЯ СТОРОНА (21-29): движение ВЛЕВО от Бесплатной стоянки к "Отправляйтесь в тюрьму"
        if (21...29).contains(index) {
            let position = index - 20 // 1-9 (21→1, 22→2, ..., 29→9)
            let x = boardSize - CGFloat(position) * cellSize - offset
            let y = offset
            return CGPoint(x: x, y: y)
        }
        
        // ЛЕВАЯ СТОРОНА (31-39): движение ВНИЗ от "Отправляйтесь в тюрьму" к Старту
        let position = index - 30 // 1-9 (31→1, 32→2, ..., 39→9)
        let x = offset
        let y = CGFloat(position) * cellSize + offset
        return CGPoint(x: x, y: y)
    }
}
