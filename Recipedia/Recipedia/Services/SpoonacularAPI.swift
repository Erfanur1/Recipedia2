//
//  SpoonacularAPI.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case apiError(String)
    case rateLimitExceeded
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .apiError(let message):
            return message
        case .rateLimitExceeded:
            return "API rate limit exceeded. Try again later."
        case .noData:
            return "No data received from server"
        }
    }
}

class SpoonacularAPI {
    static let shared = SpoonacularAPI()
    
    private let apiKey = Constants.spoonacularAPIKey
    private let baseURL = Constants.baseURL
    
    // MARK: - Search Recipes
    func searchRecipes(
        query: String,
        cuisine: String? = nil,
        diet: String? = nil,
        type: String? = nil,
        number: Int = 20,
        offset: Int = 0
    ) async throws -> RecipeSearchResponse {
        
        var components = URLComponents(string: "\(baseURL)/recipes/complexSearch")!
        var queryItems = [
            URLQueryItem(name: "apiKey", value: apiKey),
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "number", value: "\(number)"),
            URLQueryItem(name: "offset", value: "\(offset)"),
            URLQueryItem(name: "addRecipeInformation", value: "true"),
            URLQueryItem(name: "fillIngredients", value: "true")
        ]
        
        if let cuisine = cuisine {
            queryItems.append(URLQueryItem(name: "cuisine", value: cuisine))
        }
        if let diet = diet {
            queryItems.append(URLQueryItem(name: "diet", value: diet))
        }
        if let type = type {
            queryItems.append(URLQueryItem(name: "type", value: type))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        print("🌐 API Request: \(url.absoluteString)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.networkError(NSError(domain: "", code: -1))
            }
            
            print("📡 Response Status: \(httpResponse.statusCode)")
            
            // Check for rate limit
            if httpResponse.statusCode == 402 {
                throw APIError.rateLimitExceeded
            }
            
            guard httpResponse.statusCode == 200 else {
                throw APIError.apiError("Status code: \(httpResponse.statusCode)")
            }
            
            let decoder = JSONDecoder()
            let searchResponse = try decoder.decode(RecipeSearchResponse.self, from: data)
            print("✅ Found \(searchResponse.results.count) recipes")
            return searchResponse
            
        } catch let error as DecodingError {
            print("❌ Decoding Error: \(error)")
            throw APIError.decodingError(error)
        } catch let error as APIError {
            throw error
        } catch {
            print("❌ Network Error: \(error)")
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Get Recipe Details
    func getRecipeDetails(id: Int) async throws -> Recipe {
        let url = URL(string: "\(baseURL)/recipes/\(id)/information?apiKey=\(apiKey)&includeNutrition=false")!
        
        print("🌐 Fetching recipe details for ID: \(id)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw APIError.networkError(NSError(domain: "", code: -1))
            }
            
            let recipe = try JSONDecoder().decode(Recipe.self, from: data)
            print("✅ Recipe details fetched: \(recipe.title)")
            return recipe
            
        } catch let error as DecodingError {
            throw APIError.decodingError(error)
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Extract Recipe from URL (for Share Extension)
    func extractRecipeFromURL(url: String) async throws -> Recipe {
        var components = URLComponents(string: "\(baseURL)/recipes/extract")!
        components.queryItems = [
            URLQueryItem(name: "apiKey", value: apiKey),
            URLQueryItem(name: "url", value: url)
        ]
        
        guard let requestURL = components.url else {
            throw APIError.invalidURL
        }
        
        print("🌐 Extracting recipe from URL: \(url)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: requestURL)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw APIError.apiError("Failed to extract recipe from URL")
            }
            
            let recipe = try JSONDecoder().decode(Recipe.self, from: data)
            print("✅ Recipe extracted: \(recipe.title)")
            return recipe
            
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Get Random Recipes
    func getRandomRecipes(number: Int = 10, tags: String? = nil) async throws -> [Recipe] {
        var components = URLComponents(string: "\(baseURL)/recipes/random")!
        var queryItems = [
            URLQueryItem(name: "apiKey", value: apiKey),
            URLQueryItem(name: "number", value: "\(number)")
        ]
        
        if let tags = tags {
            queryItems.append(URLQueryItem(name: "tags", value: tags))
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        print("🌐 Fetching \(number) random recipes")
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            struct RandomRecipesResponse: Codable {
                let recipes: [Recipe]
            }
            
            let response = try JSONDecoder().decode(RandomRecipesResponse.self, from: data)
            print("✅ Found \(response.recipes.count) random recipes")
            return response.recipes
            
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Search by Ingredients
    func searchByIngredients(ingredients: [String], number: Int = 10) async throws -> [Recipe] {
        var components = URLComponents(string: "\(baseURL)/recipes/findByIngredients")!
        components.queryItems = [
            URLQueryItem(name: "apiKey", value: apiKey),
            URLQueryItem(name: "ingredients", value: ingredients.joined(separator: ",")),
            URLQueryItem(name: "number", value: "\(number)"),
            URLQueryItem(name: "ranking", value: "2") // Maximize used ingredients
        ]
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        print("🌐 Searching with ingredients: \(ingredients.joined(separator: ", "))")
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let recipes = try JSONDecoder().decode([Recipe].self, from: data)
            print("✅ Found \(recipes.count) recipes with those ingredients")
            return recipes
            
        } catch {
            throw APIError.networkError(error)
        }
    }
}
