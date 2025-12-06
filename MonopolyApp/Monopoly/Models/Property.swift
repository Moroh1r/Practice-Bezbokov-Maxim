//
//  Property.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation

class Property: ObservableObject, Identifiable, BoardSpace {
    let id = UUID()
    let name: String
    let position: Int
    let purchasePrice: Int
    let rent: [Int]
    let mortgageValue: Int
    let group: PropertyGroup
    let buildingCost: Int?
    
    @Published var ownerID: UUID?
    @Published var isMortgaged: Bool
    @Published var houseCount: Int
    @Published var hasHotel: Bool
    
    private weak var _owner: Player?
    
    let maxHouses = 4
    
    init(name: String, position: Int, price: Int, rent: [Int], group: PropertyGroup, buildingCost: Int?) {
        self.name = name
        self.position = position
        self.purchasePrice = price
        
        if rent.isEmpty {
            self.rent = [0, 0, 0, 0, 0, 0]
        } else {
            self.rent = rent
        }
        
        self.mortgageValue = price / 2
        self.group = group
        self.buildingCost = buildingCost
        self.isMortgaged = false
        self.houseCount = 0
        self.hasHotel = false
        self._owner = nil
        self.ownerID = nil
    }
    
    var currentRent: Int {
        if isMortgaged { return 0 }
        
        if hasHotel {
            if rent.count > 5 {
                return rent[5]
            } else if !rent.isEmpty {
                return rent[rent.count - 1] * 2
            } else {
                return 0
            }
        } else {
            let index = min(houseCount, rent.count - 1)
            if index >= 0 && index < rent.count {
                return rent[index]
            } else if !rent.isEmpty {
                return rent.last ?? 0
            } else {
                return 0
            }
        }
    }
    
    var canBuildHouses: Bool {
        return buildingCost != nil && !isMortgaged
    }
    
    var canBuildHouse: Bool {
        return canBuildHouses &&
               houseCount < maxHouses &&
               !hasHotel
    }
    
    var canBuildHotel: Bool {
        return canBuildHouses &&
               houseCount == maxHouses &&
               !hasHotel
    }
    
    var canSellHouse: Bool {
        return houseCount > 0 && !hasHotel && !isMortgaged
    }
    
    var canSellHotel: Bool {
        return hasHotel && !isMortgaged
    }
    
    var houseSellPrice: Int {
        return (buildingCost ?? 0) / 2
    }
    
    var hotelSellPrice: Int {
        return (buildingCost ?? 0) / 2
    }
    
    var owner: Player? {
        get {
            return _owner
        }
        set {
            _owner = newValue
            ownerID = newValue?.id
        }
    }
    
    func setOwner(_ player: Player?) {
        _owner = player
        ownerID = player?.id
    }
    
    func clearOwner() {
        _owner = nil
        ownerID = nil
    }
    
    var isOwned: Bool {
        return _owner != nil
    }
    
    var isUnowned: Bool {
        return _owner == nil
    }
    
    var propertyValue: Int {
        var value = purchasePrice
        if canBuildHouses {
            value += (buildingCost ?? 0) * houseCount
            if hasHotel {
                value += buildingCost ?? 0
            }
        }
        return value
    }
    
    var currentStateDescription: String {
        var description = "\(name)"
        
        if isMortgaged {
            description += " (в залоге)"
        } else if hasHotel {
            description += " (отель)"
        } else if houseCount > 0 {
            description += " (\(houseCount) дом(ов))"
        }
        
        if let owner = _owner {
            description += ", владелец: \(owner.name)"
        } else {
            description += ", свободна"
        }
        
        return description
    }
    
    func isOwned(by player: Player) -> Bool {
        guard let owner = _owner else { return false }
        return owner.id == player.id
    }
}
