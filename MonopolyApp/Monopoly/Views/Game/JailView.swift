//
//  JailView.swift
//  monopoly
//
//  Created by Maximetrious on 02.12.2025.
//

import SwiftUI

struct JailView: View {
    @ObservedObject var gameManager: GameManager
    
    var body: some View {
        VStack(spacing: 20) {
            // Заголовок
            HStack {
                Image(systemName: "lock.fill")
                    .font(.title)
                    .foregroundColor(.red)
                
                Text("ТЮРЬМА")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
            }
            .padding(.top)
            
            Text("Игрок \(gameManager.currentPlayer.name)")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Ходов в тюрьме: \(gameManager.currentPlayer.jailTurns)/3")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
            
            Divider()
                .background(Color.white.opacity(0.3))
                .padding(.horizontal)
            
            // Опции
            VStack(spacing: 12) {
                // Опция 1: Заплатить 50$
                JailOptionButton(
                    title: "Заплатить 50$",
                    subtitle: "Немедленный выход",
                    icon: "dollarsign.circle.fill",
                    color: .green,
                    isDisabled: !gameManager.currentPlayer.canAfford(50),
                    action: { gameManager.payJailFine() }
                )
                
                // Опция 2: Использовать карту
                JailOptionButton(
                    title: "Карта освобождения",
                    subtitle: "Осталось: \(gameManager.currentPlayer.getOutOfJailCards)",
                    icon: "key.fill",
                    color: .yellow,
                    isDisabled: gameManager.currentPlayer.getOutOfJailCards == 0,
                    action: { gameManager.useGetOutOfJailCard() }
                )
                
                // Опция 3: Ждать дубль
                JailOptionButton(
                    title: "Ждать дубль",
                    subtitle: "Еще \(3 - gameManager.currentPlayer.jailTurns) попыток",
                    icon: "dice.fill",
                    color: .blue,
                    isDisabled: false,
                    action: { gameManager.stayInJail() }
                )
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
        .frame(width: 300, height: 400)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.2, green: 0.2, blue: 0.3),
                    Color(red: 0.1, green: 0.1, blue: 0.2)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.red.opacity(0.5), lineWidth: 2)
        )
    }
}

struct JailOptionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let isDisabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isDisabled ? color.opacity(0.5) : color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(isDisabled ? .white.opacity(0.5) : .white)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(isDisabled ? .white.opacity(0.3) : .white.opacity(0.7))
                }
                
                Spacer()
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isDisabled ? color.opacity(0.3) : color, lineWidth: 1)
            )
        }
        .disabled(isDisabled)
    }
}
