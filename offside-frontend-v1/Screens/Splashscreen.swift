//
//  Splashscreen.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import SwiftUI

struct Splashscreen: View {
    // MARK: - Properties
    var onComplete: () -> Void
    
    // MARK: - Animation States
    @State private var ballOffset: CGFloat = -500
    @State private var ballRotation: Double = 0
    @State private var isVibrating = false
    @State private var showLightning = false
    @State private var lightningPaths: [LightningPath] = []
    @State private var showText = false
    @State private var glitchOffset: CGSize = .zero
    @State private var glitchColor: Color = .red
    @State private var typedText = ""
    @State private var showClock = false
    @State private var clockBounce: CGFloat = 0
    @State private var clockRotation: Double = 0
    @State private var shouldTransition = false
    
    private let fullSubtitle = "AI Hors-Sujet"
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "0A0A0C")
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Ball Container
                ZStack {
                    // Lightning effects
                    ForEach(lightningPaths) { lightning in
                        LightningBolt(path: lightning)
                            .stroke(Color(hex: "FF3B30"), lineWidth: 3)
                            .opacity(showLightning ? 1 : 0)
                    }
                    
                    // Soccer Ball (Logo)
                    Image("offside1")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(ballRotation))
                        .offset(x: isVibrating ? CGFloat.random(in: -3...3) : 0,
                               y: ballOffset + (isVibrating ? CGFloat.random(in: -3...3) : 0))
                        .shadow(color: Color(hex: "FF3B30").opacity(0.5), radius: 20)
                        .shadow(color: Color(hex: "00F5D4").opacity(0.3), radius: 30)
                }
                .frame(height: 200)
                
                // Branding Text
                if showText {
                    VStack(spacing: 16) {
                        // "Offside" with glitch effect
                        ZStack {
                            // Background layers for glitch
                            Text("Offside")
                                .font(.system(size: 56, weight: .heavy, design: .rounded))
                                .foregroundColor(Color(hex: "FF3B30"))
                                .offset(x: glitchOffset.width, y: glitchOffset.height)
                                .opacity(0.7)
                            
                            Text("Offside")
                                .font(.system(size: 56, weight: .heavy, design: .rounded))
                                .foregroundColor(Color(hex: "00F5D4"))
                                .offset(x: -glitchOffset.width, y: -glitchOffset.height)
                                .opacity(0.7)
                            
                            // Main text
                            Text("Offside")
                                .font(.system(size: 56, weight: .heavy, design: .rounded))
                                .foregroundColor(.white)
                        }
                        
                        // Subtitle with typing effect
                        Text(typedText)
                            .font(.system(size: 18, weight: .medium, design: .monospaced))
                            .foregroundColor(Color(hex: "00F5D4"))
                            .opacity(0.8)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
                
                Spacer()
                
                // Fast ticking clock
                if showClock {
                    ClockIcon()
                        .frame(width: 30, height: 30)
                        .offset(y: clockBounce)
                        .rotationEffect(.degrees(clockRotation))
                }
            }
            .padding(.bottom, 50)
            
            // Transition overlay
            if shouldTransition {
                Color.white
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    // MARK: - Animation Sequence
    private func startAnimation() {
        // 1. Ball drop animation
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            ballOffset = 0
        }
        
        withAnimation(.linear(duration: 0.5)) {
            ballRotation = 360
        }
        
        // 2. Start vibration and lightning after ball lands
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            startVibration()
            startLightning()
            showText = true
            startGlitchEffect()
            startTypingEffect()
        }
        
        // 3. Show clock
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            showClock = true
            startClockAnimation()
        }
        
        // 4. Transition after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            triggerTransition()
        }
    }
    
    private func startVibration() {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            if isVibrating {
                // Continuous vibration
            } else {
                timer.invalidate()
            }
        }
        isVibrating = true
    }
    
    private func startLightning() {
        // Generate random lightning paths
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { timer in
            if showLightning {
                generateLightningBolts()
            }
        }
        showLightning = true
    }
    
    private func generateLightningBolts() {
        lightningPaths = (0..<5).map { _ in
            LightningPath(
                startAngle: Double.random(in: 0...360),
                length: CGFloat.random(in: 40...80)
            )
        }
        
        // Remove lightning after short duration
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            lightningPaths.removeAll()
        }
    }
    
    private func startGlitchEffect() {
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if showText && !shouldTransition {
                withAnimation(.linear(duration: 0.05)) {
                    glitchOffset = CGSize(
                        width: CGFloat.random(in: -3...3),
                        height: CGFloat.random(in: -2...2)
                    )
                    glitchColor = Bool.random() ? Color(hex: "FF3B30") : Color(hex: "00F5D4")
                }
            } else {
                timer.invalidate()
            }
        }
    }
    
    private func startTypingEffect() {
        var currentIndex = 0
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
            if currentIndex < fullSubtitle.count {
                let index = fullSubtitle.index(fullSubtitle.startIndex, offsetBy: currentIndex)
                typedText += String(fullSubtitle[index])
                currentIndex += 1
            } else {
                timer.invalidate()
            }
        }
    }
    
    private func startClockAnimation() {
        // Fast bounce
        withAnimation(.easeInOut(duration: 0.15).repeatForever(autoreverses: true)) {
            clockBounce = -10
        }
        
        // Fast rotation
        withAnimation(.linear(duration: 0.5).repeatForever(autoreverses: false)) {
            clockRotation = 360
        }
    }
    
    private func triggerTransition() {
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        withAnimation(.easeInOut(duration: 0.5)) {
            shouldTransition = true
        }
        
        // Navigate to main screen
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            onComplete()
        }
    }
}

#Preview {
    Splashscreen(onComplete: {})
}
