//
//  Recipe.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import Foundation

// MARK: - Recipe Model (matches Spoonacular API)
struct Recipe: Codable, Identifiable {
    let id: Int
    let title: String
    let image: String?
    let imageType: String?
    let servings: Int?
    let readyInMinutes: Int?
    let summary: String?
    let cuisines: [String]?
    let dishTypes: [String]?
    let diets: [String]?
    let instructions: String?
    let extendedIngredients: [Ingredient]?
    let aggregateLikes: Int?
    let healthScore: Double?
    let pricePerServing: Double?
    let sourceUrl: String?
    
    // Computed property for display
    var imageURL: URL? {
        guard let image = image else { return nil }
        return URL(string: image)
    }
    
    // Computed property for cooking time display
    var cookingTimeDisplay: String {
        guard let minutes = readyInMinutes else { return "N/A" }
        if minutes < 60 {
            return "\(minutes) min"
        } else {
            let hours = minutes / 60
            let mins = minutes % 60
            return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
        }
    }
    
    // Display for servings
    var servingsDisplay: String {
        guard let servings = servings else { return "N/A" }
        return "\(servings) servings"
    }
}

// MARK: - API Response Models
struct RecipeSearchResponse: Codable {
    let results: [Recipe]
    let offset: Int
    let number: Int
    let totalResults: Int
}

// MARK: - Mock Data for Testing
extension Recipe {
    static let mock = Recipe(
        id: 1,
        title: "Spaghetti Carbonara",
        image: "https://spoonacular.com/recipeImages/1-312x231.jpg",
        imageType: "jpg",
        servings: 4,
        readyInMinutes: 30,
        summary: "A classic Italian pasta dish made with eggs, cheese, and pancetta. This creamy and delicious recipe is perfect for a quick weeknight dinner.",
        cuisines: ["Italian"],
        dishTypes: ["lunch", "main course", "dinner"],
        diets: nil,
        instructions: "1. Bring a large pot of salted water to boil and cook the spaghetti according to package directions.\n2. While pasta cooks, fry the pancetta in a large skillet until crispy.\n3. In a bowl, whisk together eggs, parmesan cheese, and black pepper.\n4. Drain pasta, reserving 1 cup of pasta water.\n5. Add hot pasta to the skillet with pancetta.\n6. Remove from heat and quickly stir in the egg mixture, adding pasta water as needed to create a creamy sauce.\n7. Serve immediately with extra parmesan cheese.",
        extendedIngredients: [
            Ingredient(id: 1, name: "spaghetti", amount: 400, unit: "g", original: "400g spaghetti"),
            Ingredient(id: 2, name: "eggs", amount: 4, unit: "", original: "4 large eggs"),
            Ingredient(id: 3, name: "pancetta", amount: 150, unit: "g", original: "150g pancetta, diced"),
            Ingredient(id: 4, name: "parmesan cheese", amount: 100, unit: "g", original: "100g grated parmesan cheese"),
            Ingredient(id: 5, name: "black pepper", amount: 1, unit: "tsp", original: "1 tsp freshly ground black pepper")
        ],
        aggregateLikes: 250,
        healthScore: 45.0,
        pricePerServing: 3.50,
        sourceUrl: "https://example.com/recipe"
    )
    
    static let mock2 = Recipe(
        id: 2,
        title: "Caesar Salad",
        image: "https://spoonacular.com/recipeImages/2-312x231.jpg",
        imageType: "jpg",
        servings: 2,
        readyInMinutes: 15,
        summary: "Fresh and crispy Caesar salad with homemade dressing, croutons, and parmesan cheese.",
        cuisines: ["American"],
        dishTypes: ["salad", "side dish"],
        diets: ["vegetarian"],
        instructions: "1. Wash and chop romaine lettuce.\n2. Make dressing by whisking together mayo, lemon juice, garlic, and anchovies.\n3. Toss lettuce with dressing.\n4. Top with croutons and parmesan cheese.",
        extendedIngredients: [
            Ingredient(id: 6, name: "romaine lettuce", amount: 1, unit: "head", original: "1 head romaine lettuce"),
            Ingredient(id: 7, name: "caesar dressing", amount: 100, unit: "ml", original: "100ml caesar dressing"),
            Ingredient(id: 8, name: "croutons", amount: 50, unit: "g", original: "50g croutons")
        ],
        aggregateLikes: 100,
        healthScore: 80.0,
        pricePerServing: 2.50,
        sourceUrl: nil
    )
    
    static let mock3 = Recipe(
        id: 3,
        title: "Chocolate Cake",
        image: "https://spoonacular.com/recipeImages/3-312x231.jpg",
        imageType: "jpg",
        servings: 8,
        readyInMinutes: 60,
        summary: "Rich, moist chocolate cake perfect for celebrations. Decadent chocolate frosting included.",
        cuisines: nil,
        dishTypes: ["dessert"],
        diets: ["vegetarian"],
        instructions: "1. Preheat oven to 350°F.\n2. Mix dry ingredients.\n3. Combine wet ingredients.\n4. Mix wet and dry together.\n5. Bake for 30-35 minutes.\n6. Let cool and frost.",
        extendedIngredients: [
            Ingredient(id: 9, name: "flour", amount: 200, unit: "g", original: "200g all-purpose flour"),
            Ingredient(id: 10, name: "cocoa powder", amount: 75, unit: "g", original: "75g cocoa powder"),
            Ingredient(id: 11, name: "eggs", amount: 3, unit: "", original: "3 eggs")
        ],
        aggregateLikes: 500,
        healthScore: 10.0,
        pricePerServing: 4.00,
        sourceUrl: nil
    )
    
    static let mockList: [Recipe] = [mock, mock2, mock3]
}
