//
//  TradeView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct TradeView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedPlayerIndex = 0
    @State private var offerMoney: String = ""
    @State private var requestMoney: String = ""
    @State private var selectedOfferProperties: Set<UUID> = []
    @State private var selectedRequestProperties: Set<UUID> = []
    @State private var showConfirmation = false
    @State private var tradeMessage: String = ""
    
    var currentPlayer: Player {
        gameManager.currentPlayer
    }
    
    var otherPlayers: [Player] {
        gameManager.getOtherPlayers()
    }
    
    var selectedPlayer: Player? {
        guard otherPlayers.indices.contains(selectedPlayerIndex) else { return nil }
        return otherPlayers[selectedPlayerIndex]
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Заголовок
                HStack {
                    Text("ТОРГОВЛЯ")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Button("Закрыть") {
                        dismiss()
                    }
                    .font(.subheadline)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                
                if otherPlayers.isEmpty {
                    Spacer()
                    Text("Нет других игроков для торговли")
                        .foregroundColor(.gray)
                    Spacer()
                } else {
                    Form {
                        // Выбор игрока
                        Section(header: Text("Торговать с:")) {
                            Picker("Игрок", selection: $selectedPlayerIndex) {
                                ForEach(0..<otherPlayers.count, id: \.self) { index in
                                    Text(otherPlayers[index].name)
                                        .tag(index)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                        
                        // Предложение текущего игрока
                        Section(header: Text("Я предлагаю:")) {
                            // Деньги
                            HStack {
                                Text("Деньги:")
                                TextField("0", text: $offerMoney)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .frame(width: 100)
                                Text("$")
                            }
                            
                            // Недвижимость текущего игрока
                            if !currentPlayer.properties.isEmpty {
                                Text("Недвижимость:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                ForEach(currentPlayer.properties) { property in
                                    PropertyTradeRow(
                                        property: property,
                                        isSelected: selectedOfferProperties.contains(property.id),
                                        action: {
                                            togglePropertySelection(
                                                propertyId: property.id,
                                                in: &selectedOfferProperties
                                            )
                                        }
                                    )
                                }
                            } else {
                                Text("У вас нет недвижимости")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        // Запрос другому игроку
                        Section(header: Text("Я хочу получить:")) {
                            // Деньги
                            HStack {
                                Text("Деньги:")
                                TextField("0", text: $requestMoney)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .frame(width: 100)
                                Text("$")
                            }
                            
                            // Недвижимость другого игрока
                            if let player = selectedPlayer, !player.properties.isEmpty {
                                Text("Недвижимость:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                ForEach(player.properties) { property in
                                    PropertyTradeRow(
                                        property: property,
                                        isSelected: selectedRequestProperties.contains(property.id),
                                        action: {
                                            togglePropertySelection(
                                                propertyId: property.id,
                                                in: &selectedRequestProperties
                                            )
                                        }
                                    )
                                }
                            } else {
                                Text("У игрока нет недвижимости")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        // Итог торговли
                        Section(header: Text("Итог сделки:")) {
                            TradeSummaryView(
                                offerMoney: Int(offerMoney) ?? 0,
                                requestMoney: Int(requestMoney) ?? 0,
                                offerProperties: currentPlayer.properties.filter {
                                    selectedOfferProperties.contains($0.id)
                                },
                                requestProperties: selectedPlayer?.properties.filter {
                                    selectedRequestProperties.contains($0.id)
                                } ?? []
                            )
                        }
                        
                        // Кнопка предложить сделку
                        Section {
                            Button(action: {
                                proposeTrade()
                            }) {
                                HStack {
                                    Spacer()
                                    Text("Предложить сделку")
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    Spacer()
                                }
                                .padding(.vertical, 12)
                                .background(canProposeTrade ? Color.green : Color.gray)
                                .cornerRadius(10)
                            }
                            .disabled(!canProposeTrade)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .alert("Предложение сделки", isPresented: $showConfirmation) {
                Button("Отмена", role: .cancel) { }
                Button("Отправить") {
                    sendTradeProposal()
                }
            } message: {
                Text(tradeMessage)
            }
        }
    }
    
    private var canProposeTrade: Bool {
        let hasOffer = !offerMoney.isEmpty || !selectedOfferProperties.isEmpty
        let hasRequest = !requestMoney.isEmpty || !selectedRequestProperties.isEmpty
        return hasOffer && hasRequest && selectedPlayer != nil
    }
    
    private func togglePropertySelection(propertyId: UUID, in selection: inout Set<UUID>) {
        if selection.contains(propertyId) {
            selection.remove(propertyId)
        } else {
            selection.insert(propertyId)
        }
    }
    
    private func proposeTrade() {
        guard let targetPlayer = selectedPlayer else { return }
        
        let offerAmount = Int(offerMoney) ?? 0
        let requestAmount = Int(requestMoney) ?? 0
        
        let offerProps = currentPlayer.properties.filter { selectedOfferProperties.contains($0.id) }
        let requestProps = targetPlayer.properties.filter { selectedRequestProperties.contains($0.id) }
        
        // Формируем сообщение для подтверждения
        var message = "Вы предлагаете \(currentPlayer.name) → \(targetPlayer.name):\n\n"
        
        if offerAmount > 0 {
            message += "💰 \(offerAmount)$\n"
        }
        
        if !offerProps.isEmpty {
            message += "🏠 Недвижимость:\n"
            for property in offerProps {
                message += "   • \(property.name)\n"
            }
        }
        
        message += "\nВзамен вы хотите получить:\n"
        
        if requestAmount > 0 {
            message += "💰 \(requestAmount)$\n"
        }
        
        if !requestProps.isEmpty {
            message += "🏠 Недвижимость:\n"
            for property in requestProps {
                message += "   • \(property.name)\n"
            }
        }
        
        tradeMessage = message
        showConfirmation = true
    }
    
    private func sendTradeProposal() {
        guard let targetPlayer = selectedPlayer else { return }
        
        let offerAmount = Int(offerMoney) ?? 0
        let requestAmount = Int(requestMoney) ?? 0
        
        let offerProps = currentPlayer.properties.filter { selectedOfferProperties.contains($0.id) }
        let requestProps = targetPlayer.properties.filter { selectedRequestProperties.contains($0.id) }
        
        // Отправляем предложение через GameManager
        let success = gameManager.proposeTrade(
            to: targetPlayer,
            offerMoney: offerAmount,
            requestMoney: requestAmount,
            offerProperties: offerProps,
            requestProperties: requestProps
        )
        
        if success {
            print("✅ Предложение торговли отправлено игроку \(targetPlayer.name)")
            dismiss()
        } else {
            print("❌ Не удалось отправить предложение торговли")
        }
    }
}

struct PropertyTradeRow: View {
    let property: Property
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(property.name)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    Text("\(property.purchasePrice)$ • \(property.group.displayName)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

struct TradeSummaryView: View {
    let offerMoney: Int
    let requestMoney: Int
    let offerProperties: [Property]
    let requestProperties: [Property]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Предложение
            HStack {
                VStack(alignment: .leading) {
                    Text("Отдаете:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if offerMoney > 0 {
                        Text("💰 \(offerMoney)$")
                            .font(.subheadline)
                    }
                    
                    if !offerProperties.isEmpty {
                        ForEach(offerProperties.prefix(2)) { property in
                            Text("🏠 \(property.name)")
                                .font(.caption)
                        }
                        
                        if offerProperties.count > 2 {
                            Text("+ еще \(offerProperties.count - 2)")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.blue)
                
                Spacer()
                
                // Получение
                VStack(alignment: .trailing) {
                    Text("Получаете:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if requestMoney > 0 {
                        Text("💰 \(requestMoney)$")
                            .font(.subheadline)
                    }
                    
                    if !requestProperties.isEmpty {
                        ForEach(requestProperties.prefix(2)) { property in
                            Text("🏠 \(property.name)")
                                .font(.caption)
                        }
                        
                        if requestProperties.count > 2 {
                            Text("+ еще \(requestProperties.count - 2)")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            
            Divider()
            
            // Баланс денег
            let netBalance = requestMoney - offerMoney
            if netBalance != 0 {
                HStack {
                    Text("Баланс денег:")
                    Spacer()
                    Text("\(netBalance > 0 ? "+" : "")\(netBalance)$")
                        .foregroundColor(netBalance > 0 ? .green : .red)
                        .fontWeight(.bold)
                }
                .font(.caption)
            }
            
            // Обмен недвижимости
            if !offerProperties.isEmpty || !requestProperties.isEmpty {
                HStack {
                    Text("Обмен недвижимости:")
                    Spacer()
                    Text("\(offerProperties.count) ↔ \(requestProperties.count)")
                        .fontWeight(.bold)
                }
                .font(.caption)
            }
        }
        .padding(.vertical, 5)
    }
}
