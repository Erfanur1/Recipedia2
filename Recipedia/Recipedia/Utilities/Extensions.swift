//
//  Extensions.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

// MARK: - Color Extensions
extension Color {
    // Primary Colors - Warm Red Theme
    static let recipePrimary = Color(red: 220/255, green: 38/255, blue: 38/255) // #DC2626
    static let recipeAccent = Color(red: 248/255, green: 113/255, blue: 113/255) // #F87171
    static let recipeOrange = Color(red: 220/255, green: 38/255, blue: 38/255) // Keep for backwards compatibility
    
    // Background Colors
    static let recipeBg = Color(.systemBackground)
    static let recipeSecondaryBg = Color(.secondarySystemBackground)
    static let recipeTertiaryBg = Color(.tertiarySystemBackground)
    
    // Gradient Colors
    static let recipeGradientStart = Color(red: 220/255, green: 38/255, blue: 38/255)
    static let recipeGradientEnd = Color(red: 248/255, green: 113/255, blue: 113/255)
}

// MARK: - View Extensions
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

// MARK: - Custom Shapes
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - String Extensions
extension String {
    // Remove HTML tags from recipe summaries
    var strippingHTML: String {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
    
    // Capitalize first letter
    var capitalizedFirst: String {
        return prefix(1).capitalized + dropFirst()
    }
}

// MARK: - Double Extensions
extension Double {
    // Format currency
    var asCurrency: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }
}
