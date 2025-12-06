//
//  MenuView.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import SwiftUI

struct MainMenuView: View {
    @StateObject private var appState = AppState.shared
    
    var body: some View {
        ZStack {
            // Фон
            LinearGradient(
                colors: [Color(red: 0.1, green: 0.3, blue: 0.7),
                        Color(red: 0.3, green: 0.1, blue: 0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Основное содержимое
            VStack(spacing: 0) {
                Spacer()
                
                LogoView()
                
                Spacer()
                    .frame(height: 40)
                
                MenuButtonsView(appState: appState)
                
                Spacer()
                
                FooterMenuView()
                    .padding(.bottom, 20)
            }
        }
    }
}

struct LogoView: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "building.2.fill")
                .font(.system(size: 70))
                .foregroundColor(.white)
                .shadow(radius: 5)
            
            Text("MONOPOLY")
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(radius: 3)
        }
    }
}

struct MenuButtonsView: View {
    let appState: AppState
    
    var body: some View {
        VStack(spacing: 16) {
            MenuButton(
                title: "Новая игра",
                subtitle: "Начать новую партию",
                icon: "play.fill",
                color: .blue,
                action: {
                    appState.changeScreen(to: .playerSelection)
                }
            )
            
            MenuButton(
                title: "Правила",
                subtitle: "Как играть в Монополию",
                icon: "book.fill",
                color: .green,
                action: {
                    appState.changeScreen(to: .rules)
                }
            )
            
            MenuButton(
                title: "Выход",
                subtitle: "Завершить игру",
                icon: "power",
                color: .red,
                action: {
                    #if DEBUG
                    print("Выход из игры")
                    #else
                    exit(0)
                    #endif
                }
            )
        }
        .padding(.horizontal, 30)
    }
}

struct MenuButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                // Иконка
                Circle()
                    .fill(color)
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: icon)
                            .font(.title2)
                            .foregroundColor(.white)
                    )
                
                // Текст
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Стрелка
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(MenuScaleButtonStyle()) // ИСПРАВЛЕНО: используем другое имя
    }
}

// ИСПРАВЛЕНО: переименовано, чтобы избежать конфликта
struct MenuScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct FooterMenuView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Dev and UI By Bezbokov Maxim")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.8))
        }
    }
}
