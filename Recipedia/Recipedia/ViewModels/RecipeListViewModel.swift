//
//  RecipeListViewModel.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import Foundation
import SwiftUI

@MainActor
class RecipeListViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var hasMore = true
    
    private let apiService = SpoonacularAPI.shared
    private var currentOffset = 0
    private let pageSize = 20
    
    // MARK: - Load Random Recipes (for Home Screen)
    func loadRandomRecipes() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedRecipes = try await apiService.getRandomRecipes(number: 10)
            self.recipes = fetchedRecipes
        } catch let error as APIError {
            self.errorMessage = error.errorDescription
            print("❌ Error loading random recipes: \(error.errorDescription ?? "Unknown")")
        } catch {
            self.errorMessage = "An unexpected error occurred"
            print("❌ Unexpected error: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Search Recipes
    func searchRecipes(
        query: String,
        cuisine: String? = nil,
        diet: String? = nil,
        type: String? = nil
    ) async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        currentOffset = 0
        
        do {
            let response = try await apiService.searchRecipes(
                query: query,
                cuisine: cuisine,
                diet: diet,
                type: type,
                number: pageSize,
                offset: currentOffset
            )
            
            self.recipes = response.results
            self.hasMore = response.results.count == pageSize
            
        } catch let error as APIError {
            self.errorMessage = error.errorDescription
            print("❌ Search error: \(error.errorDescription ?? "Unknown")")
        } catch {
            self.errorMessage = "An unexpected error occurred"
            print("❌ Unexpected error: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Load More (Pagination)
    func loadMore(query: String) async {
        guard !isLoading, hasMore else { return }
        
        isLoading = true
        currentOffset += pageSize
        
        do {
            let response = try await apiService.searchRecipes(
                query: query,
                number: pageSize,
                offset: currentOffset
            )
            
            self.recipes.append(contentsOf: response.results)
            self.hasMore = response.results.count == pageSize
            
        } catch {
            print("❌ Error loading more: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Clear Results
    func clearResults() {
        recipes = []
        currentOffset = 0
        hasMore = true
        errorMessage = nil
    }
}
