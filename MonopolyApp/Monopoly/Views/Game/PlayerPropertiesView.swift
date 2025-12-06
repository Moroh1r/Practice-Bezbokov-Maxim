//
//  PlayerPropertiesView.swift
//  monopoly
//
//  Created by Maximetrious on 03.12.2025.
//

import SwiftUI

struct PlayerPropertiesView: View {
    @ObservedObject var gameManager: GameManager
    @Environment(\.dismiss) private var dismiss
    let player: Player
    
    var body: some View {
        NavigationView {
            VStack {
                if player.properties.isEmpty {
                    emptyStateView
                } else {
                    propertiesListView
                }
            }
            .navigationTitle("Недвижимости \(player.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "building.2.crop.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("У игрока нет недвижимости")
                .font(.headline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var propertiesListView: some View {
        List {
            // Группируем по цветам
            ForEach(PropertyGroup.allCases, id: \.self) { group in
                let groupProperties = player.properties.filter { $0.group == group }
                
                if !groupProperties.isEmpty {
                    Section(header: Text(group.displayName)) {
                        ForEach(groupProperties) { property in
                            PropertyRowView(
                                property: property,
                                gameManager: gameManager,
                                player: player
                            )
                        }
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
}

struct PropertyRowView: View {
    let property: Property
    let gameManager: GameManager
    let player: Player
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(property.name)
                    .font(.headline)
                
                Spacer()
                
                // Статус залога
                if property.isMortgaged {
                    Text("В залоге")
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            // Информация о домах/отелях
            if property.canBuildHouses {
                HStack {
                    if property.hasHotel {
                        HStack(spacing: 4) {
                            Image(systemName: "building.fill")
                                .foregroundColor(.red)
                            Text("Отель")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    } else if property.houseCount > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "house.fill")
                                .foregroundColor(.green)
                            Text("\(property.houseCount) дом(а)")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Spacer()
                    
                    // Кнопка управления
                    if property.owner?.id == gameManager.currentPlayer.id {
                        Button("Управлять") {
                            gameManager.openPropertyManagement(for: property)
                        }
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(6)
                    }
                }
            }
            
            // Арендная плата
            Text("Аренда: \(property.currentRent)$")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
