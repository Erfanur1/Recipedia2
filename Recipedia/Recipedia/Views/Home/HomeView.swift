//
//  HomeView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = RecipeListViewModel()
    @State private var selectedCategory: String? = nil
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var filteredRecipes: [Recipe] {
        guard let category = selectedCategory else {
            return viewModel.recipes
        }
        
        return viewModel.recipes.filter { recipe in
            recipe.dishTypes?.contains { type in
                type.lowercased().contains(category.lowercased())
            } ?? false
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🔥")
                            .font(.system(size: 50))
                        
                        Text("Welcome to Recipedia!")
                            .font(.title3)
                            .fontWeight(.bold)
                        
                        Text("Discover thousands of recipes")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 8)
                    
                    // WORKING Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            // All button
                            FilterChip(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(["Breakfast", "Lunch", "Dinner", "Dessert"], id: \.self) { category in
                                FilterChip(
                                    title: category,
                                    isSelected: selectedCategory == category
                                ) {
                                    if selectedCategory == category {
                                        selectedCategory = nil
                                    } else {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Loading, Error, or Content
                    if viewModel.isLoading && viewModel.recipes.isEmpty {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.2)
                                .tint(.recipePrimary)
                            Text("Loading delicious recipes...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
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
                                Task {
                                    await viewModel.loadRandomRecipes()
                                }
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
                        .frame(maxWidth: .infinity)
                        .frame(height: 300)
                        .padding()
                    } else if viewModel.recipes.isEmpty {
                        VStack(spacing: 16) {
                            Text("No recipes loaded yet")
                                .foregroundColor(.secondary)
                            Button("Load Recipes") {
                                Task {
                                    await viewModel.loadRandomRecipes()
                                }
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
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                    } else if filteredRecipes.isEmpty {
                        // No recipes match the filter
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                            
                            Text("No \(selectedCategory ?? "") recipes")
                                .font(.headline)
                            
                            Text("Try a different category")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Button("Show All") {
                                selectedCategory = nil
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.recipeAccent.opacity(0.2))
                            .foregroundColor(.recipePrimary)
                            .cornerRadius(10)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                    } else {
                        // Recipe Grid - FIXED SPACING
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filteredRecipes) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    RecipeCardView(recipe: recipe)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 16)
                        .animation(.easeInOut, value: selectedCategory)
                    }
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("Recipedia")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                selectedCategory = nil
                await viewModel.loadRandomRecipes()
            }
            .task {
                // Load recipes when view appears
                if viewModel.recipes.isEmpty {
                    await viewModel.loadRandomRecipes()
                }
            }
        }
    }
}

// MARK: - Working Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected ?
                    LinearGradient(
                        colors: [Color.recipePrimary, Color.recipeAccent],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(
                        colors: [Color.recipeAccent.opacity(0.2), Color.recipePrimary.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(isSelected ? .white : .recipePrimary)
                .cornerRadius(20)
                .shadow(color: isSelected ? Color.recipePrimary.opacity(0.3) : Color.clear, radius: 4, x: 0, y: 2)
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

#Preview {
    HomeView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
