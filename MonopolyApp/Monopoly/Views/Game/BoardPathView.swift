//
//  BoardPathView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct BoardPathView: View {
    var body: some View {
        ZStack {
            // Прямоугольник пути
            RoundedRectangle(cornerRadius: 5)
                .stroke(Color.blue.opacity(0.3), lineWidth: 4)
                .padding(20)
            
            // Стрелки с абсолютными координатами
            Group {
                // Нижняя - вправо
                ArrowView(direction: .right)
                    .position(x: 175, y: 310)
                
                // Правая - вверх
                ArrowView(direction: .up)
                    .position(x: 310, y: 175)
                
                // Верхняя - влево
                ArrowView(direction: .left)
                    .position(x: 175, y: 40)
                
                // Левая - вниз
                ArrowView(direction: .down)
                    .position(x: 40, y: 175)
            }
        }
        .frame(width: 350, height: 350)
    }
}

struct ArrowView: View {
    let direction: ArrowDirection
    
    var body: some View {
        Image(systemName: arrowIcon)
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.blue.opacity(0.8))
    }
    
    private var arrowIcon: String {
        switch direction {
        case .right: return "arrow.right"
        case .up: return "arrow.up"
        case .left: return "arrow.left"
        case .down: return "arrow.down"
        }
    }
}

enum ArrowDirection {
    case right, up, left, down
}
