//
//  Message.swift
//  offside-frontend-v1
//
//  Created by sayari amin on 18/12/2025.
//

import Foundation

struct Message: Identifiable, Equatable {
    let id: UUID
    let text: String
    let isUser: Bool
    let timestamp: Date
    let rotation: Double // For AI bubble chaos
    
    init(id: UUID = UUID(), text: String, isUser: Bool, timestamp: Date = Date(), rotation: Double = 0) {
        self.id = id
        self.text = text
        self.isUser = isUser
        self.timestamp = timestamp
        self.rotation = rotation
    }
}

