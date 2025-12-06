//
//  PlayerSelectionView.swift
//  monopoly
//
//  Created by Maximetrious on 04.12.2025.
//

import SwiftUI

struct PlayerSelectionView: View {
    @StateObject private var appState = AppState.shared
    @State private var selectedPlayerCount = 2
    @State private var playerNames: [String] = ["Игрок 1", "Игрок 2", "Игрок 3", "Игрок 4"]
    @State private var playerTokens: [PlayerToken] = [.car, .dog, .hat, .ship]
    
    var body: some View {
        ZStack {
            backgroundView
            
            VStack(spacing: 0) {
                headerView
                
                ScrollView {
                    VStack(spacing: 25) {
                        titleView
                        
                        playerCountSelectionView
                        
                        playersSettingsView
                        
                        Spacer()
                        
                        actionButtonsView
                    }
                    .padding()
                }
            }
        }
    }
    
    // MARK: - Основные компоненты (максимально простые)
    
    private var backgroundView: some View {
        LinearGradient(
            colors: [Color(red: 0.1, green: 0.3, blue: 0.7),
                    Color(red: 0.3, green: 0.1, blue: 0.6)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Text("MONOPOLY")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundColor(.white)
                .shadow(radius: 2)
            
            Text("Настройка новой игры")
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
        )
    }
    
    private var titleView: some View {
        Text("Настройка игры")
            .font(.system(size: 32, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .padding(.top, 10)
    }
    
    private var playerCountSelectionView: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Количество игроков")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            HStack(spacing: 0) {
                ForEach([2, 3, 4], id: \.self) { count in
                    playerCountButton(count: count)
                }
            }
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
    
    private var playersSettingsView: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Настройки игроков")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            ForEach(0..<selectedPlayerCount, id: \.self) { index in
                playerSettingsRow(index: index)
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
    
    private var actionButtonsView: some View {
        VStack(spacing: 15) {
            Button(action: startGame) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Начать игру")
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(15)
            }
            
            Button("Назад") {
                appState.changeScreen(to: .mainMenu)
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.blue.opacity(0.3))
            .cornerRadius(15)
        }
        .padding(.horizontal)
        .padding(.bottom, 30)
    }
    
    // MARK: - Вспомогательные компоненты
    
    private func playerCountButton(count: Int) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3)) {
                selectedPlayerCount = count
            }
        }) {
            VStack(spacing: 8) {
                Image(systemName: playerCountIcon(count))
                    .font(.title2)
                
                Text("\(count)")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(count == 2 ? "игрока" : "игроков")
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .foregroundColor(selectedPlayerCount == count ? .white : .white.opacity(0.6))
            .background(selectedPlayerCount == count ? Color.blue.opacity(0.5) : Color.clear)
        }
    }
    
    private func playerSettingsRow(index: Int) -> some View {
        HStack(spacing: 15) {
            // Номер игрока
            Text("\(index + 1)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(Color.blue)
                .clipShape(Circle())
            
            // Выбор токена
            tokenButton(for: index)
            
            // Поле для имени
            nameTextField(for: index)
        }
    }
    
    private func tokenButton(for index: Int) -> some View {
        Button(action: {
            // Пока временно просто меняем токен по кругу
            let allTokens: [PlayerToken] = [.car, .dog, .hat, .ship, .thimble, .boot]
            if let currentIndex = allTokens.firstIndex(of: playerTokens[index]) {
                let nextIndex = (currentIndex + 1) % allTokens.count
                playerTokens[index] = allTokens[nextIndex]
            }
        }) {
            PlayerTokenView(
                player: Player(name: playerNames[index], token: playerTokens[index]),
                isCurrentPlayer: false
            )
            .scaleEffect(1.5)
        }
    }
    
    private func nameTextField(for index: Int) -> some View {
        TextField("Имя игрока", text: $playerNames[index])
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.9))
            .cornerRadius(10)
            .foregroundColor(.black)
    }
    
    // MARK: - Вспомогательные методы
    
    private func playerCountIcon(_ count: Int) -> String {
        switch count {
        case 2: return "person.2.fill"
        case 3: return "person.3.fill"
        case 4: return "person.3.sequence.fill"
        default: return "person.fill"
        }
    }
    
    private func startGame() {
        // Создаем игроков
        let players = (0..<selectedPlayerCount).map { index in
            Player(
                name: playerNames[index],
                token: playerTokens[index],
                balance: 1500
            )
        }
        
        // Создаем GameManager
        let gameManager = GameManager(players: players)
        
        // Сохраняем GameManager в AppState
        appState.currentGameManager = gameManager
        
        // Переходим к игровому полю
        appState.changeScreen(to: .gameBoard)
    }
}
