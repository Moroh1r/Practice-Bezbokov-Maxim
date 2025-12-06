//
//  EventHistoryView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct EventHistoryView: View {
    @Binding var isPresented: Bool
    @ObservedObject var gameManager: GameManager
    @State private var selectedFilter: EventFilter = .all
    
    enum EventFilter {
        case all, diceRolls, property, trading, cards, jail, money, move
        
        var title: String {
            switch self {
            case .all: return "Все события"
            case .diceRolls: return "Броски кубиков"
            case .property: return "Недвижимость"
            case .trading: return "Торговля"
            case .cards: return "Карты"
            case .jail: return "Тюрьма"
            case .money: return "Деньги"
            case .move: return "Перемещения"
            }
        }
    }
    
    var filteredEvents: [GameEvent] {
        if selectedFilter == .all {
            return gameManager.gameEvents
        }
        
        return gameManager.gameEvents.filter { event in
            switch selectedFilter {
            case .diceRolls: return event.type == .diceRoll
            case .property: return event.type == .property
            case .trading: return event.type == .trade
            case .cards: return event.type == .card
            case .jail: return event.type == .jail
            case .money: return event.type == .money
            case .move: return event.type == .move
            default: return true
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Заголовок
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.purple)
                
                Text("ХРОНОЛОГИЯ СОБЫТИЙ")
                    .font(.headline)
                    .foregroundColor(.purple)
                
                Spacer()
                
                // Кнопка очистки
                Button(action: {
                    gameManager.clearEvents()
                }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .font(.title2)
                }
                .disabled(gameManager.gameEvents.isEmpty)
                
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .font(.title2)
                }
            }
            .padding()
            .background(Color.purple.opacity(0.1))
            
            // Фильтры
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach([EventFilter.all, .diceRolls, .property, .trading, .cards, .jail, .money, .move], id: \.self) { filter in
                        FilterButton(
                            title: filter.title,
                            isSelected: selectedFilter == filter,
                            action: { selectedFilter = filter }
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }
            
            // Информация о текущем ходе
            HStack {
                Text("Текущий ход: \(gameManager.currentTurn)")
                    .font(.caption)
                    .foregroundColor(.purple)
                
                Spacer()
                
                Text("Событий: \(gameManager.gameEvents.count)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            .padding(.bottom, 5)
            
            // Список событий
            if filteredEvents.isEmpty {
                emptyStateView
            } else {
                eventsListView
            }
            
            // Кнопка закрытия
            Button("Закрыть") {
                isPresented = false
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.purple)
            .cornerRadius(15)
            .padding()
        }
        .frame(width: 360, height: 550)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Нет событий")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("События появятся здесь по мере игры")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxHeight: .infinity)
        .padding()
    }
    
    private var eventsListView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(filteredEvents) { event in
                    EventRow(event: event)
                }
            }
            .padding(.bottom, 20)
        }
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .purple)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.purple : Color.purple.opacity(0.1))
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                )
        }
    }
}

struct EventRow: View {
    let event: GameEvent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Заголовок события
            HStack {
                // Иконка типа события
                Image(systemName: event.type.icon)
                    .font(.caption)
                    .foregroundColor(event.type.color)
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ход \(event.turn)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.purple)
                    
                    Text(event.playerName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Text(timeString(from: event.timestamp))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            // Описание события
            Text(event.description)
                .font(.body)
                .foregroundColor(.secondary)
                .padding(.leading, 24)
            
            Divider()
                .padding(.top, 8)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground).opacity(0.5))
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
