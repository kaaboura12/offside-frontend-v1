//
//  HomeScreen.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import SwiftUI

struct HomeScreen: View {
    @StateObject private var viewModel = ChatViewModel()
    @State private var pepperOffset: CGFloat = 0
    @State private var pepperAngle: Double = 0
    @State private var soccerBallRotation: Double = 0
    @State private var isSpinning: Bool = false
    @Namespace private var messageAnimation
    
    var body: some View {
        ZStack {
            // Deep midnight charcoal background
            Color(hex: "#0A0A0C")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Connection Status Indicator
                connectionStatusView
                
                // Chat Messages
                chatMessagesView
                
                // Chat Input - The Panic Field
                chatInputView
            }
            .offset(x: viewModel.shouldShakeScreen ? CGFloat.random(in: -5...5) : 0,
                   y: viewModel.shouldShakeScreen ? CGFloat.random(in: -5...5) : 0)
            .animation(.easeInOut(duration: 0.1).repeatCount(5, autoreverses: true), value: viewModel.shouldShakeScreen)
            
            // Floating Tunisian Flair
            if !viewModel.messages.filter({ !$0.isUser }).isEmpty {
                floatingEmoji
            }
        }
    }
    
    // MARK: - Connection Status View
    private var connectionStatusView: some View {
        HStack {
            Circle()
                .fill(connectionStatusColor)
                .frame(width: 8, height: 8)
                .shadow(color: connectionStatusColor.opacity(0.5), radius: 4)
            
            Text(connectionStatusText)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.3))
    }
    
    private var connectionStatusColor: Color {
        switch viewModel.connectionState {
        case .connected:
            return .green
        case .connecting, .reconnecting:
            return .yellow
        case .disconnected, .failed:
            return .red
        }
    }
    
    private var connectionStatusText: String {
        switch viewModel.connectionState {
        case .connected:
            return "Connected"
        case .connecting:
            return "Connecting..."
        case .reconnecting:
            return "Reconnecting..."
        case .disconnected:
            return "Disconnected"
        case .failed:
            return "Connection Failed"
        }
    }
    
    // MARK: - Chat Messages View
    private var chatMessagesView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.messages) { message in
                        MessageBubbleView(message: message)
                            .id(message.id)
                            .matchedGeometryEffect(id: message.id, in: messageAnimation)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(16)
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                if let lastMessage = viewModel.messages.last {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
    }
    
    // MARK: - Chat Input View
    private var chatInputView: some View {
        HStack(spacing: 12) {
            // Text Field with Red Glow
            TextField("Type your chaos...", text: $viewModel.currentMessage)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .padding(16)
                .background(Color(hex: "#1C1C1E"))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#FF3B30"), lineWidth: 2)
                        .shadow(color: Color(hex: "#FF3B30").opacity(0.5), radius: 8, x: 0, y: 0)
                        .shadow(color: Color(hex: "#FF3B30").opacity(0.3), radius: 16, x: 0, y: 0)
                )
                .onSubmit {
                    sendMessage()
                }
            
            // Robot AI Send Button
            Button(action: {
                sendMessage()
            }) {
                Text("🤖")
                    .font(.system(size: 32))
                    .rotationEffect(.degrees(soccerBallRotation))
                    .animation(.linear(duration: 0.5), value: soccerBallRotation)
            }
            .disabled(viewModel.currentMessage.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(viewModel.currentMessage.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1.0)
        }
        .padding(16)
        .background(Color.black.opacity(0.8))
    }
    
    // MARK: - Floating Emoji
    private var floatingEmoji: some View {
        Text("🌶️")
            .font(.system(size: 24))
            .offset(x: cos(pepperAngle * .pi / 180) * 30, y: sin(pepperAngle * .pi / 180) * 30)
            .position(x: UIScreen.main.bounds.width - 60, y: 200 + pepperOffset)
            .onAppear {
                withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                    pepperAngle = 360
                }
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    pepperOffset = 50
                }
            }
    }
    
    // MARK: - Helper Methods
    private func sendMessage() {
        // Spin the robot AI
        isSpinning = true
        withAnimation(.linear(duration: 0.5)) {
            soccerBallRotation += 360
        }
        
        viewModel.sendMessage()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isSpinning = false
        }
    }
}

// MARK: - Message Bubble View
struct MessageBubbleView: View {
    let message: Message
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer()
                userBubble
            } else {
                aiBubble
                Spacer()
            }
        }
    }
    
    private var userBubble: some View {
        Text(message.text)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.white)
            .padding(16)
            .background(Color(hex: "#1C1C1E"))
            .cornerRadius(16)
            .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: .trailing)
    }
    
    private var aiBubble: some View {
        Text(message.text)
            .font(.system(size: 16, weight: .medium, design: .monospaced))
            .foregroundColor(.white)
            .padding(16)
            .background(Color(hex: "#0A0A0C"))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#00F5D4"), lineWidth: 2)
            )
            .rotationEffect(.degrees(message.rotation))
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: .leading)
            .shadow(color: Color(hex: "#00F5D4").opacity(0.3), radius: 8, x: 0, y: 0)
    }
}

#Preview {
    HomeScreen()
}
