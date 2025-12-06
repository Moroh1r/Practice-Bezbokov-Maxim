//
//  ContentView.swift
//  monopoly
//
//  Created by Maximetrious on 20.11.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState.shared
    
    var body: some View {
        ZStack {
            // Красивый градиентный фон для всего приложения
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.3, blue: 0.7),
                    Color(red: 0.3, green: 0.1, blue: 0.6)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Красивая шапка (только для главных экранов)
                if shouldShowHeader {
                    HeaderView()
                }
                
                // Основное содержимое
                Group {
                    switch appState.currentScreen {
                    case .mainMenu:
                        MainMenuView()
                    case .playerSelection:
                        PlayerSelectionView()
                    case .gameBoard:
                        if let gameManager = appState.currentGameManager {
                            GameBoardView(gameManager: gameManager)
                        } else {
                            // Если нет gameManager, создаем дефолтный
                            let players = [
                                Player(name: "Игрок 1", token: .car),
                                Player(name: "Игрок 2", token: .dog)
                            ]
                            let defaultGameManager = GameManager(players: players)
                            GameBoardView(gameManager: defaultGameManager)
                        }
                    case .gameOver:
                        if let gameManager = appState.currentGameManager {
                            GameOverView(gameManager: gameManager)
                        } else {
                            fallbackGameOverView
                        }
                    case .rules:
                        RulesView()
                    }
                }
                .transition(.opacity.combined(with: .scale(0.95)))
            }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: appState.currentScreen)
    }
    
    // Показывать шапку только на главных экранах
    private var shouldShowHeader: Bool {
        switch appState.currentScreen {
        case .mainMenu, .gameOver, .rules:
            return true
        case .playerSelection, .gameBoard:
            return false
        }
    }
    
    private var fallbackGameOverView: some View {
        VStack(spacing: 30) {
            Text("Игра завершена")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            Text("Игровая сессия не найдена")
                .font(.title2)
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
            
            Button("Главное меню") {
                appState.changeScreen(to: .mainMenu)
            }
            .buttonStyle(GradientButtonStyle())
        }
        .padding(30)
    }
}

// MARK: - HeaderView
struct HeaderView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("MONOPOLY")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(radius: 2)
            
            Text("Классическая настольная игра")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(.top, 10)
        .padding(.bottom, 20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.2, green: 0.4, blue: 0.8),
                    Color(red: 0.3, green: 0.2, blue: 0.7)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .overlay(
                Rectangle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
        )
    }
}

// MARK: - GameOverView
struct GameOverView: View {
    @ObservedObject var gameManager: GameManager
    @StateObject private var appState = AppState.shared
    
    var winner: Player? {
        // Если остался один игрок - он победитель
        if gameManager.players.count == 1 {
            return gameManager.players.first
        }
        
        // Иначе ищем игрока с максимальным капиталом
        return gameManager.players.max(by: { $0.balance < $1.balance })
    }
    
    var body: some View {
        VStack(spacing: 30) {
            if let winner = winner {
                winnerView(for: winner)
            } else {
                noWinnerView
            }
            
            Spacer()
            
            actionButtons
        }
        .padding(30)
    }
    
    private func winnerView(for winner: Player) -> some View {
        VStack(spacing: 30) {
            Text("🎉 Победа!")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            Text("\(winner.name) выиграл!")
                .font(.title2)
                .foregroundColor(.white.opacity(0.9))
            
            winnerStatsView(for: winner)
        }
    }
    
    private func winnerStatsView(for winner: Player) -> some View {
        let totalHouses = winner.properties.reduce(0) { $0 + $1.houseCount }
        let totalHotels = winner.properties.filter { $0.hasHotel }.count
        let propertyValue = winner.properties.reduce(0) { $0 + $1.purchasePrice }
        let totalValue = winner.balance + propertyValue
        
        return VStack(spacing: 15) {
            StatRow(title: "Финальный баланс", value: "\(winner.balance)$")
            StatRow(title: "Недвижимость", value: "\(winner.properties.count) объектов")
            StatRow(title: "Дома/Отели", value: "\(totalHouses) домов, \(totalHotels) отелей")
            StatRow(title: "Стоимость недвижимости", value: "\(propertyValue)$")
            StatRow(title: "Общий капитал", value: "\(totalValue)$")
                .font(.headline)
                .foregroundColor(.yellow)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
    
    private var noWinnerView: some View {
        VStack(spacing: 30) {
            Text("Игра завершена")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundColor(.white)
            
            Text("Нет явного победителя")
                .font(.title2)
                .foregroundColor(.white.opacity(0.9))
            
            playersStatsView
        }
    }
    
    private var playersStatsView: some View {
        VStack(spacing: 15) {
            ForEach(gameManager.players.sorted(by: { $0.balance > $1.balance })) { player in
                HStack {
                    PlayerTokenView(player: player, isCurrentPlayer: false)
                        .scaleEffect(0.8)
                    
                    Text(player.name)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(player.balance)$")
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 15) {
            Button("Новая игра") {
                appState.changeScreen(to: .playerSelection)
            }
            .buttonStyle(GradientButtonStyle())
            
            Button("Главное меню") {
                appState.changeScreen(to: .mainMenu)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String
    var font: Font = .body
    var color: Color = .white
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.white.opacity(0.8))
            Spacer()
            Text(value)
                .foregroundColor(color)
                .fontWeight(.semibold)
                .font(font)
        }
    }
}

// MARK: - Предварительный просмотр
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
