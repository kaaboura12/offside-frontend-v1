//
//  SocketService.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import Foundation
import SocketIO

enum ConnectionState {
    case disconnected
    case connecting
    case connected
    case reconnecting
    case failed
}

protocol SocketServiceDelegate: AnyObject {
    func didConnect()
    func didDisconnect(reason: String)
    func didReceiveMessage(_ message: String)
    func didReceiveError(_ error: String)
    func connectionStateChanged(_ state: ConnectionState)
}

class SocketService {
    private var manager: SocketManager?
    private var socket: SocketIOClient?
    private let baseURL: String
    weak var delegate: SocketServiceDelegate?
    
    private(set) var connectionState: ConnectionState = .disconnected
    
    init(baseURL: String) {
        self.baseURL = baseURL
    }
    
    func connect() {
        guard connectionState != .connected && connectionState != .connecting else {
            return
        }
        
        updateConnectionState(.connecting)
        
        guard let url = URL(string: baseURL) else {
            updateConnectionState(.failed)
            delegate?.didReceiveError("Invalid server URL")
            return
        }
        
        let config: SocketIOClientConfiguration = [
            .log(false),
            .compress,
            .reconnects(true),
            .reconnectAttempts(5),
            .reconnectWait(1000),
            .forceWebsockets(true) // Use websocket transport for mobile
        ]
        
        manager = SocketManager(socketURL: url, config: config)
        socket = manager?.defaultSocket
        
        setupHandlers()
        socket?.connect()
    }
    
    func disconnect() {
        socket?.disconnect()
        socket = nil
        manager = nil
        updateConnectionState(.disconnected)
    }
    
    func sendMessage(_ message: String) {
        guard let socket = socket, socket.status == .connected else {
            delegate?.didReceiveError("Not connected to server")
            return
        }
        
        socket.emit("message", with: [["message": message]], completion: nil)
    }
    
    private func setupHandlers() {
        guard let socket = socket else { return }
        
        // Connection handlers
        socket.on(clientEvent: .connect) { [weak self] data, ack in
            guard let self = self else { return }
            print("✅ Connected to Chaos AI")
            self.updateConnectionState(.connected)
            self.delegate?.didConnect()
        }
        
        socket.on(clientEvent: .disconnect) { [weak self] data, ack in
            guard let self = self else { return }
            let reason = (data.first as? String) ?? "Unknown reason"
            print("❌ Disconnected: \(reason)")
            self.updateConnectionState(.disconnected)
            self.delegate?.didDisconnect(reason: reason)
        }
        
        socket.on(clientEvent: .reconnect) { [weak self] data, ack in
            guard let self = self else { return }
            print("🔄 Reconnected to Chaos AI")
            self.updateConnectionState(.connected)
            self.delegate?.didConnect()
        }
        
        socket.on(clientEvent: .reconnectAttempt) { [weak self] data, ack in
            guard let self = self else { return }
            print("🔄 Attempting to reconnect...")
            self.updateConnectionState(.reconnecting)
        }
        
        socket.on(clientEvent: .error) { [weak self] data, ack in
            guard let self = self else { return }
            let error = (data.first as? Error)?.localizedDescription ?? "Connection error"
            print("❌ Connection error: \(error)")
            self.updateConnectionState(.failed)
            self.delegate?.didReceiveError(error)
        }
        
        // AI response handler
        socket.on("ai-response") { [weak self] data, ack in
            guard let self = self else { return }
            if let responseDict = data[0] as? [String: Any],
               let response = responseDict["response"] as? String {
                print("🤖 AI Response: \(response)")
                self.delegate?.didReceiveMessage(response)
            } else if let response = data[0] as? String {
                // Handle case where response comes as direct string
                print("🤖 AI Response: \(response)")
                self.delegate?.didReceiveMessage(response)
            }
        }
        
        // Error handler
        socket.on("error") { [weak self] data, ack in
            guard let self = self else { return }
            if let errorDict = data[0] as? [String: Any],
               let message = errorDict["message"] as? String {
                print("❌ Server error: \(message)")
                self.delegate?.didReceiveError(message)
            } else if let message = data[0] as? String {
                print("❌ Server error: \(message)")
                self.delegate?.didReceiveError(message)
            }
        }
    }
    
    private func updateConnectionState(_ state: ConnectionState) {
        DispatchQueue.main.async { [weak self] in
            self?.connectionState = state
            self?.delegate?.connectionStateChanged(state)
        }
    }
    
    var isConnected: Bool {
        return socket?.status == .connected
    }
}

