//
//  SearchView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = RecipeListViewModel()
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>?
    
    // FIXED: Standardized to spacing: 16
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        NavigationStack {
            Group {
                if searchText.isEmpty {
                    // Empty state
                    VStack(spacing: 20) {
                        Spacer()
                        
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.recipePrimary.opacity(0.4))
                        
                        Text("Search for Recipes")
                            .font(.title3)
                            .fontWeight(.semibold)
                        
                        Text("Search by name, ingredients, or cuisine")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        VStack(spacing: 10) {
                            Text("Try searching for:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 8) {
                                SuggestionChip(text: "Pasta") {
                                    searchText = "Pasta"
                                }
                                SuggestionChip(text: "Chicken") {
                                    searchText = "Chicken"
                                }
                                SuggestionChip(text: "Salad") {
                                    searchText = "Salad"
                                }
                            }
                        }
                        .padding(.top, 8)
                        
                        Spacer()
                    }
                    .padding()
                } else if viewModel.isLoading && viewModel.recipes.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.2)
                            .tint(.recipePrimary)
                        Text("Searching...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let errorMessage = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.recipeAccent)
                        
                        Text("Oops!")
                            .font(.headline)
                        
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Try Again") {
                            performSearch()
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                colors: [Color.recipePrimary, Color.recipeAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: Color.recipePrimary.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else if viewModel.recipes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 40))
                            .foregroundColor(.recipePrimary.opacity(0.4))
                        
                        Text("No recipes found")
                            .font(.headline)
                        
                        Text("Try searching for something else")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    // Search results - FIXED SPACING
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.recipes) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    RecipeCardView(recipe: recipe)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 16)
                        
                        // Loading more indicator
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.recipePrimary)
                                .padding()
                        }
                    }
                }
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search recipes...")
            .onChange(of: searchText) { oldValue, newValue in
                // Cancel previous search task
                searchTask?.cancel()
                
                if newValue.isEmpty {
                    viewModel.clearResults()
                } else if newValue.count >= 2 {
                    // Debounce: wait 0.5 seconds before searching
                    searchTask = Task {
                        try? await Task.sleep(nanoseconds: 500_000_000)
                        if !Task.isCancelled {
                            performSearch()
                        }
                    }
                }
            }
        }
    }
    
    private func performSearch() {
        Task {
            await viewModel.searchRecipes(query: searchText)
        }
    }
}

// MARK: - Suggestion Chip
struct SuggestionChip: View {
    let text: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [Color.recipeAccent.opacity(0.2), Color.recipePrimary.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(.recipePrimary)
                .cornerRadius(20)
        }
    }
}

#Preview {
    SearchView()
}
