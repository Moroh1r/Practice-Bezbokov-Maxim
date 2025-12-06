//
//  PlayerInfoView.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import SwiftUI

struct PlayerInfoView: View {
    let players: [Player]
    let currentPlayer: Player
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(players) { player in
                playerRow(for: player)
            }
        }
        .padding()
        .background(backgroundView)
        .cornerRadius(12)
        .shadow(radius: 5)
    }
    
    // MARK: - Компоненты
    
    private func playerRow(for player: Player) -> some View {
        let isCurrentPlayer = player.id == currentPlayer.id
        
        return HStack {
            // Фишка игрока
            PlayerTokenView(
                player: player,
                isCurrentPlayer: isCurrentPlayer
            )
            
            // Имя игрока
            playerNameView(for: player, isCurrentPlayer: isCurrentPlayer)
            
            Spacer()
            
            // Баланс игрока
            playerBalanceView(for: player)
        }
        .padding(8)
        .background(rowBackground(for: player))
        .cornerRadius(8)
    }
    
    private func playerNameView(for player: Player, isCurrentPlayer: Bool) -> some View {
        Text(player.name)
            .fontWeight(isCurrentPlayer ? .bold : .regular)
            .foregroundColor(.primary)
    }
    
    private func playerBalanceView(for player: Player) -> some View {
        Text("$\(player.balance)")
            .monospacedDigit()
            .foregroundColor(player.balance > 0 ? .green : .red)
    }
    
    private func rowBackground(for player: Player) -> Color {
        player.id == currentPlayer.id ? Color.blue.opacity(0.2) : Color.clear
    }
    
    private var backgroundView: some View {
        Color.white.opacity(0.9)
    }
}

// MARK: - Предварительный просмотр
struct PlayerInfoView_Previews: PreviewProvider {
    static var previews: some View {
        let players = [
            Player(name: "Игрок 1", token: .car, balance: 1500),
            Player(name: "Игрок 2", token: .dog, balance: 1200),
            Player(name: "Игрок 3", token: .hat, balance: -200),
            Player(name: "Игрок 4", token: .ship, balance: 800)
        ]
        
        return PlayerInfoView(
            players: players,
            currentPlayer: players[0]
        )
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
