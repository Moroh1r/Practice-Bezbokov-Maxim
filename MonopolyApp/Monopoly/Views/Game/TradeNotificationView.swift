//
//  TradeNotificationView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct TradeNotificationView: View {
    @ObservedObject var gameManager: GameManager
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Заголовок
            HStack {
                Text("ПРЕДЛОЖЕНИЯ ТОРГОВЛИ")
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Spacer()
                
                Button("Закрыть") {
                    isPresented = false
                }
                .font(.subheadline)
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            
            if gameManager.getTradeNotifications(for: gameManager.currentPlayer).isEmpty {
                Spacer()
                Text("Нет новых предложений")
                    .foregroundColor(.gray)
                    .padding()
                Spacer()
            } else {
                List {
                    ForEach(gameManager.getTradeNotifications(for: gameManager.currentPlayer)) { notification in
                        TradeNotificationItem(
                            notification: notification,
                            gameManager: gameManager,
                            onAccept: {
                                isPresented = false
                            },
                            onReject: {
                                isPresented = false
                            }
                        )
                    }
                }
            }
        }
        .frame(width: 350, height: 500)
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(radius: 10)
    }
}

struct TradeNotificationItem: View {
    let notification: GameManager.TradeNotification
    @ObservedObject var gameManager: GameManager
    let onAccept: () -> Void
    let onReject: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // От кого
            HStack {
                Text("От:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(notification.proposal.fromPlayer.name)
                    .font(.headline)
                    .foregroundColor(.blue)
                Spacer()
            }
            
            // Предложение
            VStack(alignment: .leading, spacing: 6) {
                Text("Предлагает:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if notification.proposal.offerMoney > 0 {
                    HStack {
                        Text("💰")
                        Text("\(notification.proposal.offerMoney)$")
                            .fontWeight(.medium)
                    }
                    .font(.subheadline)
                }
                
                if !notification.proposal.offerProperties.isEmpty {
                    ForEach(notification.proposal.offerProperties.prefix(2)) { property in
                        HStack {
                            Text("🏠")
                            Text(property.name)
                                .font(.caption)
                        }
                    }
                    
                    if notification.proposal.offerProperties.count > 2 {
                        Text("+ еще \(notification.proposal.offerProperties.count - 2) недвижимости")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            
            // Взамен
            VStack(alignment: .leading, spacing: 6) {
                Text("Взамен хочет:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if notification.proposal.requestMoney > 0 {
                    HStack {
                        Text("💰")
                        Text("\(notification.proposal.requestMoney)$")
                            .fontWeight(.medium)
                    }
                    .font(.subheadline)
                }
                
                if !notification.proposal.requestProperties.isEmpty {
                    ForEach(notification.proposal.requestProperties.prefix(2)) { property in
                        HStack {
                            Text("🏠")
                            Text(property.name)
                                .font(.caption)
                        }
                    }
                    
                    if notification.proposal.requestProperties.count > 2 {
                        Text("+ еще \(notification.proposal.requestProperties.count - 2) недвижимости")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            
            // Кнопки действий
            HStack(spacing: 15) {
                Button(action: {
                    // Принять предложение
                    let success = gameManager.acceptTrade(notification.proposal)
                    if success {
                        gameManager.markNotificationAsRead(notification)
                        print("✅ Предложение принято")
                        onAccept()
                    }
                }) {
                    Text("Принять")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.green)
                        .cornerRadius(8)
                }
                
                Button(action: {
                    // Отклонить предложение
                    gameManager.rejectTrade(notification.proposal)
                    gameManager.markNotificationAsRead(notification)
                    print("❌ Предложение отклонено")
                    onReject()
                }) {
                    Text("Отклонить")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.red)
                        .cornerRadius(8)
                }
            }
            .padding(.top, 5)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 5)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.secondarySystemBackground))
        )
    }
}
