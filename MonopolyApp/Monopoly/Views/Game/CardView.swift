//
//  CardView.swift
//  monopoly
//
//  Created by Maximetrious on 02.12.2025.
//

import SwiftUI

struct CardView: View {
    let card: Card
    let onClose: () -> Void
    
    var body: some View {
        ZStack {
            // Фон карты
            RoundedRectangle(cornerRadius: 20)
                .fill(cardBackground)
                .frame(width: 300, height: 400)
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
            
            VStack(spacing: 20) {
                // Заголовок колоды
                Text(card.deckType == .chance ? "ШАНС" : "КАЗНА")
                    .font(.headline)
                    .foregroundColor(cardTextColor)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(card.deckType == .chance ? Color.orange : Color.blue)
                    .cornerRadius(10)
                
                // Иконка
                Image(systemName: card.icon)
                    .font(.system(size: 60))
                    .foregroundColor(card.deckType == .chance ? .orange : .blue)
                
                // Заголовок карты
                Text(card.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(cardTextColor)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                // Описание
                Text(card.description)
                    .font(.body)
                    .foregroundColor(cardTextColor.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(12)
                
                Spacer()
                
                // Кнопка закрытия
                Button("Продолжить") {
                    onClose()
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 40)
                .padding(.vertical, 12)
                .background(card.deckType == .chance ? Color.orange : Color.blue)
                .cornerRadius(15)
                .shadow(color: card.deckType == .chance ? Color.orange.opacity(0.5) : Color.blue.opacity(0.5),
                       radius: 10, x: 0, y: 5)
            }
            .padding(30)
        }
    }
    
    private var cardBackground: LinearGradient {
        switch card.deckType {
        case .chance:
            return LinearGradient(
                gradient: Gradient(colors: [Color.yellow, Color.orange]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .communityChest:
            return LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.purple]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    private var cardTextColor: Color {
        card.deckType == .chance ? .black : .white
    }
}
