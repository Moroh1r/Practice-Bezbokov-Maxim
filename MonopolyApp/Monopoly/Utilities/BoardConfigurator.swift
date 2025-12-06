//
//  BoardConfigurator.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import Foundation

class BoardConfigurator {
    static func createStandardBoard() -> [BoardSpace] {
        var board: [BoardSpace] = []
        
        // Создаем все 40 клеток в порядке ПО ЧАСОВОЙ СТРЕЛКЕ:
        // Старт → Нижняя сторона (вправо) → Правая сторона (вверх) →
        // Верхняя сторона (влево) → Левая сторона (вниз) → Старт
        
        // 0. СТАРТ (левый нижний угол)
        board.append(ActionSpace(name: "СТАРТ", position: 0, actionType: .go))
        
        // 1. Старая дорога (Коричневая) - нижняя сторона
        board.append(Property(name: "Старая дорога", position: 1, price: 60,
                            rent: [2, 10, 30, 90, 160, 250],
                            group: .brown, buildingCost: 50))
        
        // 2. КАЗНА - нижняя сторона
        board.append(ActionSpace(name: "КАЗНА", position: 2, actionType: .communityChest))
        
        // 3. Белая улица (Коричневая) - нижняя сторона
        board.append(Property(name: "Белая улица", position: 3, price: 60,
                            rent: [4, 20, 60, 180, 320, 450],
                            group: .brown, buildingCost: 50))
        
        // 4. НАЛОГ НА ДОХОД - нижняя сторона
        board.append(ActionSpace(name: "НАЛОГ НА ДОХОД", position: 4, actionType: .incomeTax))
        
        // 5. ВОКЗАЛ 1 - нижняя сторона
        // Ж/д станция - аренда зависит от количества станций у владельца
        board.append(createRailroad(name: "ВОКЗАЛ 1", position: 5, price: 200))
        
        // 6. Улица 1 (Голубая) - нижняя сторона
        board.append(Property(name: "Улица 1", position: 6, price: 100,
                            rent: [6, 30, 90, 270, 400, 550],
                            group: .lightBlue, buildingCost: 50))
        
        // 7. ШАНС - нижняя сторона
        board.append(ActionSpace(name: "ШАНС", position: 7, actionType: .chance))
        
        // 8. Улица 2 (Голубая) - нижняя сторона
        board.append(Property(name: "Улица 2", position: 8, price: 100,
                            rent: [6, 30, 90, 270, 400, 550],
                            group: .lightBlue, buildingCost: 50))
        
        // 9. Улица 3 (Голубая) - нижняя сторона
        board.append(Property(name: "Улица 3", position: 9, price: 120,
                            rent: [8, 40, 100, 300, 450, 600],
                            group: .lightBlue, buildingCost: 50))
        
        // 10. ТЮРЬМА (правый нижний угол)
        board.append(ActionSpace(name: "ТЮРЬМА", position: 10, actionType: .jail))
        
        // 11. Улица 4 (Розовая) - правая сторона (вверх)
        board.append(Property(name: "Улица 4", position: 11, price: 140,
                            rent: [10, 50, 150, 450, 625, 750],
                            group: .pink, buildingCost: 100))
        
        // 12. ЭЛЕКТРОСТАНЦИЯ - правая сторона
        // Коммунальное предприятие - аренда зависит от броска кубиков
        board.append(createUtility(name: "ЭЛЕКТРОСТАНЦИЯ", position: 12, price: 150))
        
        // 13. Улица 5 (Розовая) - правая сторона
        board.append(Property(name: "Улица 5", position: 13, price: 140,
                            rent: [10, 50, 150, 450, 625, 750],
                            group: .pink, buildingCost: 100))
        
        // 14. Улица 6 (Розовая) - правая сторона
        board.append(Property(name: "Улица 6", position: 14, price: 160,
                            rent: [12, 60, 180, 500, 700, 900],
                            group: .pink, buildingCost: 100))
        
        // 15. ВОКЗАЛ 2 - правая сторона
        board.append(createRailroad(name: "ВОКЗАЛ 2", position: 15, price: 200))
        
        // 16. Улица 7 (Оранжевая) - правая сторона
        board.append(Property(name: "Улица 7", position: 16, price: 180,
                            rent: [14, 70, 200, 550, 750, 950],
                            group: .orange, buildingCost: 100))
        
        // 17. КАЗНА - правая сторона
        board.append(ActionSpace(name: "КАЗНА", position: 17, actionType: .communityChest))
        
        // 18. Улица 8 (Оранжевая) - правая сторона
        board.append(Property(name: "Улица 8", position: 18, price: 180,
                            rent: [14, 70, 200, 550, 750, 950],
                            group: .orange, buildingCost: 100))
        
        // 19. Улица 9 (Оранжевая) - правая сторона
        board.append(Property(name: "Улица 9", position: 19, price: 200,
                            rent: [16, 80, 220, 600, 800, 1000],
                            group: .orange, buildingCost: 100))
        
        // 20. БЕСПЛАТНАЯ СТОЯНКА (правый верхний угол)
        board.append(ActionSpace(name: "БЕСПЛАТНАЯ СТОЯНКА", position: 20, actionType: .freeParking))
        
        // 21. Улица 10 (Красная) - верхняя сторона (влево)
        board.append(Property(name: "Улица 10", position: 21, price: 220,
                            rent: [18, 90, 250, 700, 875, 1050],
                            group: .red, buildingCost: 150))
        
        // 22. ШАНС - верхняя сторона
        board.append(ActionSpace(name: "ШАНС", position: 22, actionType: .chance))
        
        // 23. Улица 11 (Красная) - верхняя сторона
        board.append(Property(name: "Улица 11", position: 23, price: 220,
                            rent: [18, 90, 250, 700, 875, 1050],
                            group: .red, buildingCost: 150))
        
        // 24. Улица 12 (Красная) - верхняя сторона
        board.append(Property(name: "Улица 12", position: 24, price: 240,
                            rent: [20, 100, 300, 750, 925, 1100],
                            group: .red, buildingCost: 150))
        
        // 25. ВОКЗАЛ 3 - верхняя сторона
        board.append(createRailroad(name: "ВОКЗАЛ 3", position: 25, price: 200))
        
        // 26. Улица 13 (Желтая) - верхняя сторона
        board.append(Property(name: "Улица 13", position: 26, price: 260,
                            rent: [22, 110, 330, 800, 975, 1150],
                            group: .yellow, buildingCost: 150))
        
        // 27. Улица 14 (Желтая) - верхняя сторона
        board.append(Property(name: "Улица 14", position: 27, price: 260,
                            rent: [22, 110, 330, 800, 975, 1150],
                            group: .yellow, buildingCost: 150))
        
        // 28. ВОДОПРОВОД - верхняя сторона
        board.append(createUtility(name: "ВОДОПРОВОД", position: 28, price: 150))
        
        // 29. Улица 15 (Желтая) - верхняя сторона
        board.append(Property(name: "Улица 15", position: 29, price: 280,
                            rent: [24, 120, 360, 850, 1025, 1200],
                            group: .yellow, buildingCost: 150))
        
        // 30. ОТПРАВЛЯЙТЕСЬ В ТЮРЬМУ (левый верхний угол)
        board.append(ActionSpace(name: "ОТПРАВЛЯЙТЕСЬ В ТЮРЬМУ", position: 30, actionType: .goToJail))
        
        // 31. Улица 16 (Зеленая) - левая сторона (вниз)
        board.append(Property(name: "Улица 16", position: 31, price: 300,
                            rent: [26, 130, 390, 900, 1100, 1275],
                            group: .green, buildingCost: 200))
        
        // 32. Улица 17 (Зеленая) - левая сторона
        board.append(Property(name: "Улица 17", position: 32, price: 300,
                            rent: [26, 130, 390, 900, 1100, 1275],
                            group: .green, buildingCost: 200))
        
        // 33. КАЗНА - левая сторона
        board.append(ActionSpace(name: "КАЗНА", position: 33, actionType: .communityChest))
        
        // 34. Улица 18 (Зеленая) - левая сторона
        board.append(Property(name: "Улица 18", position: 34, price: 320,
                            rent: [28, 150, 450, 1000, 1200, 1400],
                            group: .green, buildingCost: 200))
        
        // 35. ВОКЗАЛ 4 - левая сторона
        board.append(createRailroad(name: "ВОКЗАЛ 4", position: 35, price: 200))
        
        // 36. ШАНС - левая сторона
        board.append(ActionSpace(name: "ШАНС", position: 36, actionType: .chance))
        
        // 37. Улица 19 (Синяя) - левая сторона
        board.append(Property(name: "Улица 19", position: 37, price: 350,
                            rent: [35, 175, 500, 1100, 1300, 1500],
                            group: .darkBlue, buildingCost: 200))
        
        // 38. НАЛОГ НА РОСКОШЬ - левая сторона
        board.append(ActionSpace(name: "НАЛОГ НА РОСКОШЬ", position: 38, actionType: .luxuryTax))
        
        // 39. Улица 20 (Синяя) - левая сторона
        board.append(Property(name: "Улица 20", position: 39, price: 400,
                            rent: [50, 200, 600, 1400, 1700, 2000],
                            group: .darkBlue, buildingCost: 200))
        
        // Проверяем создание доски
        print("Доска создана по часовой стрелке: 40 клеток")
        print("Старт (0) → Тюрьма (10) → Бесплатная стоянка (20) → Отправляйтесь в тюрьму (30)")
        
        return board
    }
    
    // MARK: - Вспомогательные методы
    
    /// Создает ж/д станцию
    private static func createRailroad(name: String, position: Int, price: Int) -> Railroad {
        return Railroad(name: name, position: position, price: price)
    }
    
    /// Создает коммунальное предприятие
    private static func createUtility(name: String, position: Int, price: Int) -> Utility {
        return Utility(name: name, position: position, price: price)
    }
    
    /// Проверяет все массивы rent в доске
    private static func checkAllRentArrays(in board: [BoardSpace]) {
        for (index, space) in board.enumerated() {
            if let property = space as? Property {
                if property.rent.count != 6 {
                    print("Клетка \(index): \(property.name) - массив rent содержит \(property.rent.count) элементов вместо 6")
                }
            }
        }
    }
    
    static func getBoardSize() -> Int {
        return 40
    }
    
    // Функция для получения информации о позиции
    static func getPositionInfo(position: Int) -> String {
        switch position {
        case 0: return "СТАРТ (левый нижний угол)"
        case 10: return "ТЮРЬМА (правый нижний угол)"
        case 20: return "БЕСПЛАТНАЯ СТОЯНКА (правый верхний угол)"
        case 30: return "ОТПРАВЛЯЙТЕСЬ В ТЮРЬМУ (левый верхний угол)"
        case 1...9: return "Нижняя сторона (движение вправо)"
        case 11...19: return "Правая сторона (движение вверх)"
        case 21...29: return "Верхняя сторона (движение влево)"
        case 31...39: return "Левая сторона (движение вниз)"
        default: return "Неизвестная позиция"
        }
    }
    
    // Функция для получения следующей позиции по часовой стрелке
    static func getNextPosition(current: Int, steps: Int) -> Int {
        return (current + steps) % 40
    }
    
    // Функция для проверки прохода через старт
    static func passedGo(current: Int, next: Int) -> Bool {
        // Если перешли с высокой позиции на низкую (через 0)
        return current > next
    }
}
