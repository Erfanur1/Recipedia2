//
//  RecipeDetailView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var selectedTab = 0
    @State private var isFavorite = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero Image with gradient overlay
                ZStack(alignment: .bottomLeading) {
                    if let imageURL = recipe.imageURL {
                        AsyncImage(url: imageURL) { phase in
                            switch phase {
                            case .empty:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(height: 300)
                                    .overlay {
                                        ProgressView()
                                            .tint(.recipePrimary)
                                    }
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 300)
                                    .clipped()
                            case .failure:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(height: 300)
                                    .overlay {
                                        Image(systemName: "photo")
                                            .font(.largeTitle)
                                            .foregroundColor(.gray)
                                    }
                            @unknown default:
                                EmptyView()
                            }
                        }
                    }
                    
                    // Gradient overlay
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.6)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    .frame(height: 300)
                }
                .frame(height: 300)
                
                // Content
                VStack(alignment: .leading, spacing: 20) {
                    // Title
                    Text(recipe.title)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    // Quick Info
                    HStack(spacing: 16) {
                        InfoChip(icon: Constants.Icons.clock, text: recipe.cookingTimeDisplay, color: .recipePrimary)
                        InfoChip(icon: Constants.Icons.servings, text: recipe.servingsDisplay, color: .recipePrimary)
                        
                        if let likes = recipe.aggregateLikes {
                            InfoChip(icon: "hand.thumbsup.fill", text: "\(likes)", color: .recipeAccent)
                        }
                    }
                    
                    // Action Buttons
                    HStack(spacing: 12) {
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
                            HStack(spacing: 6) {
                                Image(systemName: isFavorite ? "heart.fill" : "heart")
                                    .font(.system(size: 16, weight: .semibold))
                                Text(isFavorite ? "Saved" : "Save")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                isFavorite ?
                                LinearGradient(
                                    colors: [Color.recipePrimary, Color.recipeAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ) :
                                LinearGradient(
                                    colors: [Color.recipeAccent.opacity(0.2), Color.recipePrimary.opacity(0.1)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(isFavorite ? .white : .recipePrimary)
                            .cornerRadius(12)
                            .shadow(color: isFavorite ? Color.recipePrimary.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                        }
                        
                        Button {
                            // TODO: Share functionality
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: Constants.Icons.share)
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Share")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [Color.recipeAccent.opacity(0.2), Color.recipePrimary.opacity(0.1)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.recipePrimary)
                            .cornerRadius(12)
                        }
                    }
                    
                    // Tab Selector
                    Picker("", selection: $selectedTab) {
                        Text("Overview").tag(0)
                        Text("Ingredients").tag(1)
                        Text("Instructions").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .tint(.recipePrimary)
                    
                    // Tab Content
                    Group {
                        switch selectedTab {
                        case 0:
                            OverviewTab(recipe: recipe)
                        case 1:
                            IngredientsView(ingredients: recipe.extendedIngredients ?? [])
                        case 2:
                            InstructionsView(instructions: recipe.instructions ?? "No instructions available")
                        default:
                            EmptyView()
                        }
                    }
                    .animation(.easeInOut, value: selectedTab)
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .top)
        .onAppear {
            isFavorite = PersistenceController.shared.isRecipeSaved(id: recipe.id)
        }
    }
}

// MARK: - Info Chip
struct InfoChip: View {
    let icon: String
    let text: String
    var color: Color = .recipePrimary
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(text)
                .font(.system(size: 12, weight: .semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(color.opacity(0.1))
        .foregroundColor(color)
        .cornerRadius(20)
    }
}

// MARK: - Overview Tab
struct OverviewTab: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let summary = recipe.summary {
                Text("About")
                    .font(.headline)
                
                Text(summary.strippingHTML)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            // Tags
            if let cuisines = recipe.cuisines, !cuisines.isEmpty {
                TagSection(title: "Cuisines", tags: cuisines)
            }
            
            if let diets = recipe.diets, !diets.isEmpty {
                TagSection(title: "Diets", tags: diets)
            }
            
            if let dishTypes = recipe.dishTypes, !dishTypes.isEmpty {
                TagSection(title: "Dish Types", tags: dishTypes)
            }
            
            // Nutrition Score
            if let healthScore = recipe.healthScore {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Health Score")
                        .font(.headline)
                    
                    HStack {
                        ProgressView(value: healthScore / 100)
                            .tint(
                                LinearGradient(
                                    colors: [Color.recipePrimary, Color.recipeAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Text("\(Int(healthScore))/100")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - Tag Section
struct TagSection: View {
    let title: String
    let tags: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            
            FlowLayout(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag.capitalizedFirst)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            LinearGradient(
                                colors: [Color.recipeAccent.opacity(0.15), Color.recipePrimary.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundColor(.recipePrimary)
                        .cornerRadius(10)
                }
            }
        }
    }
}

// MARK: - Flow Layout (for tags)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: Recipe.mock)
    }
}
