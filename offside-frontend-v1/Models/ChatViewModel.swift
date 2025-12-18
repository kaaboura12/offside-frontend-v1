//
//  ChatViewModel.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import Foundation
import Combine

class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var currentMessage: String = ""
    @Published var timeRemaining: Int = 60
    @Published var chaosLevel: Double = 0.0 // 0.0 to 1.0
    @Published var isTimerRunning: Bool = false
    @Published var shouldShakeScreen: Bool = false
    @Published var connectionState: ConnectionState = .disconnected
    @Published var connectionError: String?
    
    private var timer: Timer?
    private let maxChaosLevel: Double = 1.0
    private let socketService: SocketService
    
    init() {
        socketService = SocketService(baseURL: API.baseURL)
        socketService.delegate = self
        addWelcomeMessage()
        connectToServer()
    }
    
    deinit {
        socketService.disconnect()
        stopTimer()
    }
    
    func connectToServer() {
        socketService.connect()
    }
    
    func disconnectFromServer() {
        socketService.disconnect()
    }
    
    func startTimer() {
        guard !isTimerRunning else { return }
        isTimerRunning = true
        timeRemaining = 60
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.gameOver()
            }
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
    }
    
    func sendMessage() {
        guard !currentMessage.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        // Check connection before sending
        guard socketService.isConnected else {
            connectionError = "Not connected to server. Please check your connection."
            return
        }
        
        if !isTimerRunning {
            startTimer()
        }
        
        // Add user message
        let userMessage = Message(text: currentMessage, isUser: true)
        messages.append(userMessage)
        
        // Reset input and send via WebSocket
        let messageToSend = currentMessage
        currentMessage = ""
        connectionError = nil
        
        // Send message via WebSocket
        socketService.sendMessage(messageToSend)
    }
    
    private func handleAIResponse(_ response: String) {
        let randomRotation = Double.random(in: -2...2)
        let aiMessage = Message(
            text: response,
            isUser: false,
            rotation: randomRotation
        )
        
        messages.append(aiMessage)
        
        // Trigger screen shake
        shouldShakeScreen = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.shouldShakeScreen = false
        }
        
        // Increase chaos level
        increaseChaosLevel()
        
        // Add bonus time for keeping up
        if timeRemaining > 0 {
            timeRemaining = min(timeRemaining + 10, 60)
        }
    }
    
    private func increaseChaosLevel() {
        chaosLevel = min(chaosLevel + 0.15, maxChaosLevel)
    }
    
    private func gameOver() {
        stopTimer()
        let gameOverMessage = Message(
            text: "⏰ TIME'S UP! The chaos consumed you. Final Chaos Level: \(Int(chaosLevel * 100))% 🌶️",
            isUser: false,
            rotation: Double.random(in: -5...5)
        )
        messages.append(gameOverMessage)
    }
    
    private func addWelcomeMessage() {
        let welcomeMessage = Message(
            text: "🔥 WELCOME TO OFFSIDE 🔥\nYou vs. Time. Keep the conversation going or LOSE! 🌶️⚽",
            isUser: false,
            rotation: 0
        )
        messages.append(welcomeMessage)
    }
    
    func resetGame() {
        stopTimer()
        messages.removeAll()
        chaosLevel = 0.0
        timeRemaining = 60
        connectionError = nil
        addWelcomeMessage()
        // Reconnect if disconnected
        if !socketService.isConnected {
            connectToServer()
        }
    }
}

// MARK: - SocketServiceDelegate
extension ChatViewModel: SocketServiceDelegate {
    func didConnect() {
        DispatchQueue.main.async { [weak self] in
            self?.connectionState = .connected
            self?.connectionError = nil
        }
    }
    
    func didDisconnect(reason: String) {
        DispatchQueue.main.async { [weak self] in
            self?.connectionState = .disconnected
            if reason != "io client disconnect" {
                self?.connectionError = "Disconnected: \(reason)"
            }
        }
    }
    
    func didReceiveMessage(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.handleAIResponse(message)
        }
    }
    
    func didReceiveError(_ error: String) {
        DispatchQueue.main.async { [weak self] in
            self?.connectionError = error
            // Show error as a message in chat
            let errorMessage = Message(
                text: "⚠️ Error: \(error)",
                isUser: false,
                rotation: 0
            )
            self?.messages.append(errorMessage)
        }
    }
    
    func connectionStateChanged(_ state: ConnectionState) {
        DispatchQueue.main.async { [weak self] in
            self?.connectionState = state
        }
    }
}

