//
//  ClockIcon.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import SwiftUI

// MARK: - Clock Icon Component
struct ClockIcon: View {
    @State private var secondHandRotation: Double = 0
    
    var body: some View {
        ZStack {
            // Clock circle
            Circle()
                .stroke(Color(hex: "00F5D4"), lineWidth: 2)
            
            // Hour hand
            Rectangle()
                .fill(Color(hex: "FF3B30"))
                .frame(width: 2, height: 8)
                .offset(y: -4)
            
            // Minute hand
            Rectangle()
                .fill(Color(hex: "00F5D4"))
                .frame(width: 1.5, height: 10)
                .offset(y: -5)
                .rotationEffect(.degrees(90))
            
            // Second hand (fast rotating)
            Rectangle()
                .fill(.white)
                .frame(width: 1, height: 12)
                .offset(y: -6)
                .rotationEffect(.degrees(secondHandRotation))
            
            // Center dot
            Circle()
                .fill(.white)
                .frame(width: 3, height: 3)
        }
        .onAppear {
            withAnimation(.linear(duration: 0.5).repeatForever(autoreverses: false)) {
                secondHandRotation = 360
            }
        }
    }
}

