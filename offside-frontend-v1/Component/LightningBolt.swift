//
//  LightningBolt.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import SwiftUI

// MARK: - Lightning Path Model
struct LightningPath: Identifiable {
    let id = UUID()
    let startAngle: Double
    let length: CGFloat
}

// MARK: - Lightning Bolt Shape
struct LightningBolt: Shape {
    let path: LightningPath
    
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        
        // Convert angle to radians
        let angle = path.startAngle * .pi / 180
        
        // Start from center
        p.move(to: center)
        
        // Create jagged lightning path
        var currentLength: CGFloat = 0
        var currentPoint = center
        var currentAngle = angle
        
        while currentLength < path.length {
            let segmentLength = CGFloat.random(in: 10...20)
            let angleVariation = Double.random(in: -30...30) * .pi / 180
            currentAngle += angleVariation
            
            let nextPoint = CGPoint(
                x: currentPoint.x + CGFloat(cos(currentAngle)) * segmentLength,
                y: currentPoint.y + CGFloat(sin(currentAngle)) * segmentLength
            )
            
            p.addLine(to: nextPoint)
            currentPoint = nextPoint
            currentLength += segmentLength
        }
        
        return p
    }
}

