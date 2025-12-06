//
//  BroadSpace.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation

protocol BoardSpace {
    var name: String { get }
    var position: Int { get }
}

class Railroad: Property {
    init(name: String, position: Int, price: Int) {
        super.init(name: name, position: position, price: price, rent: [25, 50, 100, 200], group: .railroad, buildingCost: nil)
    }
}

class Utility: Property {
    init(name: String, position: Int, price: Int) {
        super.init(name: name, position: position, price: price, rent: [4, 10], group: .utility, buildingCost: nil)
    }
}

class ActionSpace: BoardSpace {
    let name: String
    let position: Int
    let actionType: ActionType
    
    init(name: String, position: Int, actionType: ActionType) {
        self.name = name
        self.position = position
        self.actionType = actionType
    }
}
