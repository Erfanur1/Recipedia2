//
//  RecipeCardView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    @State private var isFavorite = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image with gradient overlay
            ZStack(alignment: .topTrailing) {
                ZStack(alignment: .bottomLeading) {
                    if let imageURL = recipe.imageURL {
                        AsyncImage(url: imageURL) { phase in
                            switch phase {
                            case .empty:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .aspectRatio(1.2, contentMode: .fit)
                                    .overlay {
                                        ProgressView()
                                            .tint(.recipePrimary)
                                    }
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 140)
                                    .clipped()
                            case .failure:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(height: 140)
                                    .overlay {
                                        Image(systemName: "photo")
                                            .font(.largeTitle)
                                            .foregroundColor(.gray)
                                    }
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(height: 140)
                    } else {
                        Rectangle()
                            .fill(LinearGradient(
                                colors: [Color.recipeGradientStart.opacity(0.6), Color.recipeGradientEnd.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(height: 140)
                            .overlay {
                                Image(systemName: "fork.knife")
                                    .font(.largeTitle)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                    }
                    
                    // Subtle gradient overlay at bottom
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.3)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    .frame(height: 140)
                }
                
                // Favorite button
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        isFavorite.toggle()
                    }
                    if isFavorite {
                        PersistenceController.shared.saveRecipe(recipe)
                    } else {
                        PersistenceController.shared.deleteRecipe(id: recipe.id)
                    }
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isFavorite ? .recipePrimary : .white)
                        .padding(8)
                        .background(
                            Circle()
                                .fill(isFavorite ? Color.white : Color.black.opacity(0.4))
                                .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
                        )
                }
                .padding(8)
            }
            .frame(height: 140)
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(recipe.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .frame(height: 36, alignment: .top)
                
                HStack(spacing: 8) {
                    // Cooking time
                    HStack(spacing: 3) {
                        Image(systemName: Constants.Icons.clock)
                            .font(.system(size: 10))
                        Text(recipe.cookingTimeDisplay)
                            .font(.system(size: 11))
                    }
                    .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    // Servings
                    if let servings = recipe.servings {
                        HStack(spacing: 3) {
                            Image(systemName: Constants.Icons.servings)
                                .font(.system(size: 10))
                            Text("\(servings)")
                                .font(.system(size: 11))
                        }
                        .foregroundColor(.secondary)
                    }
                }
                
                // Tags
                if let dishTypes = recipe.dishTypes, !dishTypes.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(dishTypes.prefix(2), id: \.self) { tag in
                            Text(tag.capitalizedFirst)
                                .font(.system(size: 10, weight: .medium))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.recipeAccent.opacity(0.15))
                                .foregroundColor(.recipePrimary)
                                .cornerRadius(6)
                                .lineLimit(1)
                        }
                    }
                    .frame(height: 20)
                }
            }
            .padding(10)
        }
        .background(Color.recipeSecondaryBg)
        .cornerRadius(12)
        .shadow(color: Color.recipePrimary.opacity(0.08), radius: 6, x: 0, y: 3)
        .onAppear {
            isFavorite = PersistenceController.shared.isRecipeSaved(id: recipe.id)
        }
    }
}

#Preview {
    RecipeCardView(recipe: Recipe.mock)
        .frame(width: 170)
        .padding()
}
