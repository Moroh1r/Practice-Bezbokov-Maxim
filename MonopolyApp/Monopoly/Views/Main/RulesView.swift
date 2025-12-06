//
//  RulesView.swift
//  monopoly
//
//  Created by Maximetrious on 04.12.2025.
//

import SwiftUI

struct RulesView: View {
    @StateObject private var appState = AppState.shared
    
    var body: some View {
        ZStack {
            // Фон
            LinearGradient(
                colors: [Color(red: 0.1, green: 0.3, blue: 0.7),
                        Color(red: 0.3, green: 0.1, blue: 0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Заголовок "ПРАВИЛА ИГРЫ" вместо логотипа
                RulesHeaderView()
                
                // Правила с прокруткой
                ScrollView {
                    VStack(spacing: 25) {
                        // Основные правила
                        basicRulesSection
                        
                        // Движение по полю
                        movementSection
                        
                        // Покупка и управление недвижимостью
                        propertySection
                        
                        // Торговля
                        tradingSection
                        
                        // Тюрьма
                        jailSection
                        
                        // Карты
                        cardsSection
                        
                        // Конец игры
                        gameEndSection
                        
                        // Добавляем отступ внизу перед кнопкой
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
                
                // Кнопка назад
                backButton
            }
        }
    }
    
    // MARK: - Секции правил
    
    private var basicRulesSection: some View {
        RulesSectionView(
            title: "🎯 ОСНОВНЫЕ ПРАВИЛА",
            content: """
            • Играют 2-4 игрока
            • Каждый начинает с 1500$
            • Цель: стать единственным непобедимым игроком
            • Игроки ходят по очереди по часовой стрелке
            • При проходе через СТАРТ получаете 200$
            """
        )
    }
    
    private var movementSection: some View {
        RulesSectionView(
            title: "🎲 ДВИЖЕНИЕ ПО ПОЛЮ",
            content: """
            • Бросайте 2 кубика в свой ход
            • Перемещайтесь на сумму очков
            • При дубле (одинаковые значения):
              - Сделайте дополнительный ход
              - 3 дубля подряд = отправка в тюрьму
            • Попадая на клетку, выполняйте её действие
            """
        )
    }
    
    private var propertySection: some View {
        RulesSectionView(
            title: "🏠 НЕДВИЖИМОСТЬ",
            content: """
            • КУПЛЯ:
              - Свободная недвижимость: можно купить
              - Отказ от покупки: выставляется на аукцион
            • АРЕНДА:
              - Владельцу платится сумма по таблице
              - Недвижимость в залоге: аренда не взимается
            • СТРОИТЕЛЬСТВО:
              - Дома: можно строить при владении всеми улицами цвета
              - Отель: заменяет 4 дома
              - Стоимость: указана на карточке
            • ЗАЛОГ:
              - Получите 50% от стоимости недвижимости
              - Для выкупа нужно заплатить 110%
            """
        )
    }
    
    private var tradingSection: some View {
        RulesSectionView(
            title: "🤝 ТОРГОВЛЯ",
            content: """
            • В свой ход можно предложить сделку другому игроку
            • Что можно обменивать:
              - Деньги
              - Недвижимость (включая заложенную)
              - Карты освобождения из тюрьмы
            • Сделка должна быть выгодна обеим сторонам
            • Согласие: сделка исполняется немедленно
            """
        )
    }
    
    private var jailSection: some View {
        RulesSectionView(
            title: "🔒 ТЮРЬМА",
            content: """
            • В тюрьму попадаешь:
              - На клетке "Отправляйтесь в тюрьму"
              - По карточке
              - 3 дубля подряд
            • ВЫХОД ИЗ ТЮРЬМЫ:
              - Заплатить 50$ (в любой ход)
              - Выкинуть дубль (3 попытки)
              - Карта освобождения
            • В тюрьме нельзя:
              - Покупать недвижимость
              - Собирать аренду (но можно получать)
              - Строить дома
            """
        )
    }
    
    private var cardsSection: some View {
        RulesSectionView(
            title: "🃏 КАРТЫ",
            content: """
            • ШАНС (оранжевые):
              - При попадании на клетку "Шанс"
              - Следуйте инструкциям на карте
              - Карта возвращается в колоду
            • КАЗНА (синие):
              - При попадании на клетку "Казна"
              - Благотворительные фонды и штрафы
            • КАРТА ОСВОБОЖДЕНИЯ:
              - Можно продать другому игроку
              - Сохраняется до использования
            """
        )
    }
    
    private var gameEndSection: some View {
        RulesSectionView(
            title: "🏆 КОНЕЦ ИГРЫ",
            content: """
            • ИГРА ЗАВЕРШАЕТСЯ когда:
              - Остается только 1 игрок (остальные банкроты)
              - Игроки договариваются о завершении
            • БАНКРОТСТВО:
              - Не можете заплатить аренду/штраф
              - Все имущество переходит кредитору
              - Если банк - имущество выставляется на аукцион
            • ПОБЕДИТЕЛЬ:
              - Игрок с наибольшим капиталом
              - Учитываются: деньги + недвижимость + дома/отели
            """
        )
    }
    
    private var backButton: some View {
        Button("Назад в меню") {
            appState.changeScreen(to: .mainMenu)
        }
        .font(.headline)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.blue.opacity(0.3))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
        .padding(.horizontal, 30)
        .padding(.bottom, 20)
    }
}

// MARK: - Компоненты RulesView

struct RulesHeaderView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("ПРАВИЛА ИГРЫ")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .shadow(radius: 2)
                .padding(.top, 15)
            
            Text("Monopoly - классическая настольная игра")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
                .padding(.bottom, 15)
        }
        .frame(maxWidth: .infinity)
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
}

struct RulesSectionView: View {
    let title: String
    let content: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(content)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Preview

struct RulesView_Previews: PreviewProvider {
    static var previews: some View {
        RulesView()
    }
}
