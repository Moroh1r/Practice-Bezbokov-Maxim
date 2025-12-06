//
//  DiceView.swift
//  monopoly
//
//  Created by Maximetrious on 21.11.2025.
//

import SwiftUI

struct DiceView: View {
    let number: Int
    let isRolling: Bool
    let color: Color
    
    @State private var currentNumber = 1
    @State private var rotation: Double = 0
    @State private var rollingTimer: Timer?
    
    var body: some View {
        ZStack {
            // Кубик с градиентом
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            color,
                            color.opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 80)
                .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.8), lineWidth: 3)
                )
                .rotation3DEffect(
                    .degrees(rotation),
                    axis: (x: 1, y: 1, z: 0)
                )
            
            // Точки на кубике
            DiceDots(number: isRolling ? currentNumber : number)
                .foregroundColor(.white)
        }
        .onAppear {
            if isRolling {
                startRolling()
            }
        }
        .onChange(of: isRolling) { oldValue, newValue in
            if newValue {
                startRolling()
            } else {
                stopRolling()
            }
        }
        .onDisappear {
            rollingTimer?.invalidate()
        }
    }
    
    private func startRolling() {
        // Останавливаем предыдущий таймер
        rollingTimer?.invalidate()
        
        // Анимация вращения
        withAnimation(.linear(duration: 0.15).repeatForever(autoreverses: false)) {
            rotation += 360
        }
        
        // Смена чисел каждые 0.15 секунд
        rollingTimer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { timer in
            if !isRolling {
                timer.invalidate()
                return
            }
            
            withAnimation(.spring(response: 0.1)) {
                currentNumber = Int.random(in: 1...6)
            }
        }
    }
    
    private func stopRolling() {
        rollingTimer?.invalidate()
        rollingTimer = nil
        
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            rotation = 0
            currentNumber = number
        }
    }
}

struct DiceDots: View {
    let number: Int
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let dotSize = size * 0.15 // Размер точки
            
            // Центр кубика
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            
            // УМЕНЬШЕННОЕ расстояние от центра для точек
            // 0.15 вместо 0.25 - точки будут ближе к центру
            let offsetFromCenter = size * 0.15
            
            ZStack {
                // Точки на кубике
                ForEach(dotPositions(for: number, centerX: centerX, centerY: centerY, offset: offsetFromCenter), id: \.id) { dot in
                    Circle()
                        .frame(width: dotSize, height: dotSize)
                        .position(x: dot.x, y: dot.y)
                        .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .frame(width: 80, height: 80) // Фиксированный размер для DiceDots
    }
    
    private func dotPositions(for number: Int, centerX: CGFloat, centerY: CGFloat, offset: CGFloat) -> [DiceDot] {
        // Дополнительный множитель для 6 точек
        let verticalOffset = offset * 0.8
        
        switch number {
        case 1:
            // Одна точка в центре
            return [DiceDot(id: 0, x: centerX, y: centerY)]
            
        case 2:
            // Две точки по диагонали
            return [
                DiceDot(id: 0, x: centerX - offset, y: centerY - offset),
                DiceDot(id: 1, x: centerX + offset, y: centerY + offset)
            ]
            
        case 3:
            // Три точки по диагонали
            return [
                DiceDot(id: 0, x: centerX - offset, y: centerY - offset),
                DiceDot(id: 1, x: centerX, y: centerY),
                DiceDot(id: 2, x: centerX + offset, y: centerY + offset)
            ]
            
        case 4:
            // Четыре угла (ближе к центру)
            return [
                DiceDot(id: 0, x: centerX - offset, y: centerY - offset), // левый верхний
                DiceDot(id: 1, x: centerX + offset, y: centerY - offset), // правый верхний
                DiceDot(id: 2, x: centerX - offset, y: centerY + offset), // левый нижний
                DiceDot(id: 3, x: centerX + offset, y: centerY + offset)  // правый нижний
            ]
            
        case 5:
            // Четыре угла + центр
            return [
                DiceDot(id: 0, x: centerX - offset, y: centerY - offset), // левый верхний
                DiceDot(id: 1, x: centerX + offset, y: centerY - offset), // правый верхний
                DiceDot(id: 2, x: centerX, y: centerY),                  // центр
                DiceDot(id: 3, x: centerX - offset, y: centerY + offset), // левый нижний
                DiceDot(id: 4, x: centerX + offset, y: centerY + offset)  // правый нижний
            ]
            
        case 6:
            // Два столбца по три точки (ближе к центру)
            return [
                // Левый столбец
                DiceDot(id: 0, x: centerX - offset, y: centerY - verticalOffset), // верх
                DiceDot(id: 1, x: centerX - offset, y: centerY),                 // центр
                DiceDot(id: 2, x: centerX - offset, y: centerY + verticalOffset), // низ
                
                // Правый столбец
                DiceDot(id: 3, x: centerX + offset, y: centerY - verticalOffset), // верх
                DiceDot(id: 4, x: centerX + offset, y: centerY),                 // центр
                DiceDot(id: 5, x: centerX + offset, y: centerY + verticalOffset)  // низ
            ]
            
        default:
            return []
        }
    }
}

struct DiceDot: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
}

// Предварительный просмотр с визуализацией границ
struct DiceView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 30) {
            Text("Кубики Monopoly - точки внутри границ")
                .font(.title2)
                .padding()
            
            // Пример с видимой границей
            VStack(spacing: 10) {
                Text("Кубик с красной рамкой показывает границы")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                ZStack {
                    // Красная рамка для визуализации границ кубика
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.red, lineWidth: 2)
                        .frame(width: 80, height: 80)
                    
                    DiceView(number: 6, isRolling: false, color: .blue)
                }
            }
            
            // Все кубики от 1 до 6
            VStack(spacing: 10) {
                Text("Все варианты кубиков (1-6)")
                    .font(.headline)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    ForEach(1...6, id: \.self) { number in
                        VStack {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    .frame(width: 80, height: 80)
                                
                                DiceView(number: number, isRolling: false, color: .blue)
                            }
                            Text("\(number)")
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                    }
                }
                .padding()
            }
            
            // Анимированный кубик
            VStack(spacing: 10) {
                Text("Анимированный кубик")
                    .font(.headline)
                
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.green, lineWidth: 2)
                        .frame(width: 80, height: 80)
                    
                    DiceView(number: 3, isRolling: true, color: .red)
                }
                
                Text("(вращается и меняет точки)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
