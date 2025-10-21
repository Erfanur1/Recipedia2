//
//  RecipediaApp.swift
//  Recipedia
//
//  Created by Lesandu Perera on 2025-10-15.
//
// Testing Note for for commit
import SwiftUI

@main
struct RecipediaApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
