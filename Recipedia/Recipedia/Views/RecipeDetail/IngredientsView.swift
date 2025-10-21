//
//  IngredientsView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct IngredientsView: View {
    let ingredients: [Ingredient]
    @State private var checkedIngredients: Set<Int> = []
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with "Add All to Shopping List" button
            HStack {
                Text("Ingredients")
                    .font(.headline)
                
                Spacer()
                
                Button {
                    // TODO: Add all to shopping list
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: Constants.Icons.add)
                            .font(.system(size: 12, weight: .semibold))
                        Text("Add All")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        LinearGradient(
                            colors: [Color.recipePrimary, Color.recipeAccent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(color: Color.recipePrimary.opacity(0.3), radius: 4, x: 0, y: 2)
                }
            }
            
            if ingredients.isEmpty {
                Text("No ingredients available")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(ingredients) { ingredient in
                        IngredientRow(
                            ingredient: ingredient,
                            isChecked: checkedIngredients.contains(ingredient.id)
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                if checkedIngredients.contains(ingredient.id) {
                                    checkedIngredients.remove(ingredient.id)
                                } else {
                                    checkedIngredients.insert(ingredient.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Ingredient Row
struct IngredientRow: View {
    let ingredient: Ingredient
    let isChecked: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Checkbox
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(isChecked ? Color.recipePrimary : Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if isChecked {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.recipePrimary)
                    }
                }
            }
            .buttonStyle(.plain)
            
            // Ingredient text
            Text(ingredient.displayText)
                .font(.body)
                .foregroundColor(isChecked ? .secondary : .primary)
                .strikethrough(isChecked)
            
            Spacer()
            
            // Add to shopping list button
            Button {
                // TODO: Add single ingredient to shopping list
            } label: {
                Image(systemName: Constants.Icons.shoppingList)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.recipePrimary)
                    .padding(8)
                    .background(Color.recipeAccent.opacity(0.15))
                    .clipShape(Circle())
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Color.recipeSecondaryBg)
        .cornerRadius(12)
    }
}

#Preview {
    IngredientsView(ingredients: Recipe.mock.extendedIngredients ?? [])
        .padding()
}
