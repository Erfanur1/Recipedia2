//
//  Constants.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import Foundation

struct Constants {
    // MARK: - API Configuration
    // Get your API key from https://spoonacular.com/food-api/console
    static let spoonacularAPIKey = "c700c4573e3e49d4a23256ec67818f76"
    static let baseURL = "https://api.spoonacular.com"
    
    // MARK: - API Endpoints
    struct Endpoints {
        static let searchRecipes = "/recipes/complexSearch"
        static let recipeInformation = "/recipes/{id}/information"
        static let extractRecipe = "/recipes/extract"
        static let randomRecipes = "/recipes/random"
    }
    
    // MARK: - App Configuration
    struct App {
        static let recipesPerPage = 20
        static let maxSearchResults = 100
    }
    
    // MARK: - Colors (SF Symbols names)
    struct Icons {
        static let home = "house.fill"
        static let search = "magnifyingglass"
        static let favorites = "heart.fill"
        static let shoppingList = "cart.fill"
        static let clock = "clock.fill"
        static let servings = "person.2.fill"
        static let add = "plus.circle.fill"
        static let delete = "trash.fill"
        static let share = "square.and.arrow.up"
    }
    
    // MARK: - Filters
    struct Filters {
        static let cuisines = ["Italian", "Mexican", "Chinese", "Indian", "Japanese", "Thai", "French", "Greek", "American", "Mediterranean"]
        static let diets = ["Gluten Free", "Ketogenic", "Vegetarian", "Vegan", "Pescetarian", "Paleo"]
        static let mealTypes = ["Breakfast", "Lunch", "Dinner", "Snack", "Dessert"]
    }
}
