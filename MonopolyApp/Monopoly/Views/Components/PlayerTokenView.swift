//
//  PlayerTokenView.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import SwiftUI

struct PlayerTokenView: View {
    let player: Player
    let isCurrentPlayer: Bool
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Внешнее кольцо с анимацией для текущего игрока
            if isCurrentPlayer {
                Circle()
                    .strokeBorder(tokenColor, lineWidth: 2)
                    .frame(width: 26, height: 26)
                    .scaleEffect(isAnimating ? 1.2 : 1.0)
                    .opacity(isAnimating ? 0.5 : 0.8)
                    .animation(
                        Animation.easeInOut(duration: 1.0)
                            .repeatForever(autoreverses: true),
                        value: isAnimating
                    )
            }
            
            // Основной круг фишки
            Circle()
                .fill(tokenColor)
                .frame(width: 22, height: 22)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: 1.5)
                )
            
            // Буква/символ внутри
            Text(playerSymbol)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
        }
        .onAppear {
            // Запускаем анимацию пульсации для текущего игрока
            if isCurrentPlayer {
                isAnimating = true
            }
        }
        .onChange(of: isCurrentPlayer) { oldValue, newValue in
            isAnimating = newValue
        }
    }
    
    private var tokenColor: Color {
        switch player.token {
        case .car: return .red
        case .dog: return Color(red: 0.65, green: 0.45, blue: 0.25) // темно-коричневый
        case .hat: return .blue
        case .ship: return .black
        case .thimble: return .orange
        case .boot: return .green
        }
    }
    
    private var playerSymbol: String {
        // Используем первую букву имени или символ токена
        let firstLetter = String(player.name.prefix(1)).uppercased()
        
        // Альтернатива: символы для токенов
        switch player.token {
        case .car: return "🚗"
        case .dog: return "🐕"
        case .hat: return "🎩"
        case .ship: return "🚢"
        case .thimble: return "🔴"
        case .boot: return "👢"
        }
    }
}
