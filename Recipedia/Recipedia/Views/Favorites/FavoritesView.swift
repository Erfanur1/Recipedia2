//
//  FavoritesView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI
import CoreData

struct FavoritesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \SavedRecipe.savedDate, ascending: false)],
        animation: .default)
    private var savedRecipes: FetchedResults<SavedRecipe>
    
    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            Group {
                if savedRecipes.isEmpty {
                    // Empty state
                    VStack(spacing: 20) {
                        Spacer()
                        
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.recipeAccent.opacity(0.2), Color.recipePrimary.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "heart.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.recipePrimary)
                        }
                        
                        Text("No Favorites Yet")
                            .font(.title3)
                            .fontWeight(.semibold)
                        
                        Text("Save recipes to see them here")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(savedRecipes) { savedRecipe in
                                if let recipe = savedRecipe.toRecipe() {
                                    NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                        RecipeCardView(recipe: recipe)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            deleteRecipe(savedRecipe)
                                        } label: {
                                            Label("Remove from Favorites", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private func deleteRecipe(_ recipe: SavedRecipe) {
        withAnimation {
            viewContext.delete(recipe)
            try? viewContext.save()
        }
    }
}

// MARK: - SavedRecipe Extension
extension SavedRecipe {
    func toRecipe() -> Recipe? {
        return Recipe(
            id: Int(self.id),
            title: self.title ?? "Unknown Recipe",
            image: self.image,
            imageType: nil,
            servings: self.servings > 0 ? Int(self.servings) : nil,
            readyInMinutes: self.readyInMinutes > 0 ? Int(self.readyInMinutes) : nil,
            summary: self.summary,
            cuisines: self.cuisines?.components(separatedBy: ","),
            dishTypes: self.dishTypes?.components(separatedBy: ","),
            diets: nil,
            instructions: self.instructions,
            extendedIngredients: nil,
            aggregateLikes: nil,
            healthScore: nil,
            pricePerServing: nil,
            sourceUrl: self.sourceUrl
        )
    }
}

#Preview {
    FavoritesView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
