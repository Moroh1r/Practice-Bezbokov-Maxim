//
//  AppState.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation

class AppState: ObservableObject {
    @Published var currentScreen: GameScreen = .mainMenu
    @Published var currentGameManager: GameManager?
    
    static let shared = AppState()
    
    private init() {}
    
    func changeScreen(to screen: GameScreen) {
        DispatchQueue.main.async {
            self.currentScreen = screen
            print("AppState: экран изменен на \(screen)")
        }
    }
    
    func createNewGame(players: [Player]) {
        let gameManager = GameManager(players: players)
        currentGameManager = gameManager
        changeScreen(to: .gameBoard)
    }
}
