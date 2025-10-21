//
//  MainTabView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            HomeView()
                .tabItem {
                    Label("Home", systemImage: Constants.Icons.home)
                }
                .tag(0)
            
            // Search Tab
            SearchView()
                .tabItem {
                    Label("Search", systemImage: Constants.Icons.search)
                }
                .tag(1)
            
            // Favorites Tab
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: Constants.Icons.favorites)
                }
                .tag(2)
            
            // Shopping List Tab
            ShoppingListView()
                .tabItem {
                    Label("Shopping", systemImage: Constants.Icons.shoppingList)
                }
                .tag(3)
        }
        .tint(.recipePrimary)
    }
}

#Preview {
    MainTabView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
