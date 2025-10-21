//
//  Ingredient.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import Foundation

// MARK: - Ingredient Model
struct Ingredient: Codable, Identifiable {
    let id: Int
    let name: String
    let amount: Double
    let unit: String
    let original: String
    
    var displayText: String {
        return original
    }
    
    var displayAmount: String {
        if unit.isEmpty {
            return String(format: "%.0f", amount)
        } else {
            return String(format: "%.1f %@", amount, unit)
        }
    }
}
