//
//  PersistenceController.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import CoreData

class PersistenceController {
    static let shared = PersistenceController()
    
    // App Group for sharing data with extensions
    static let appGroupID = "group.com.scoreapp.Recipedia"
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Recipedia")
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        } else {
            // Configure Core Data to use App Group shared container
            if let storeURL = FileManager.default
                .containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupID)?
                .appendingPathComponent("Recipedia.sqlite") {
                
                let description = NSPersistentStoreDescription(url: storeURL)
                description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
                description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
                container.persistentStoreDescriptions = [description]
                
                print("📦 Core Data using App Group: \(storeURL.path)")
            } else {
                print("⚠️ Failed to configure App Group, using default location")
            }
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
            print("✅ Core Data loaded successfully")
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    // MARK: - Helper Methods
    
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
                print("💾 Core Data saved")
            } catch {
                print("❌ Failed to save context: \(error)")
            }
        }
    }
    
    // MARK: - Recipe Operations
    
    // Check if recipe is saved
    func isRecipeSaved(id: Int) -> Bool {
        let fetchRequest: NSFetchRequest<SavedRecipe> = SavedRecipe.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", id)
        
        do {
            let count = try container.viewContext.count(for: fetchRequest)
            return count > 0
        } catch {
            print("❌ Error checking if recipe is saved: \(error)")
            return false
        }
    }
    
    // Save a recipe
    func saveRecipe(_ recipe: Recipe) {
        let context = container.viewContext
        
        // Check if already saved
        if isRecipeSaved(id: recipe.id) {
            print("ℹ️ Recipe already saved: \(recipe.title)")
            return
        }
        
        let savedRecipe = SavedRecipe(context: context)
        savedRecipe.id = Int64(recipe.id)
        savedRecipe.title = recipe.title
        savedRecipe.image = recipe.image
        savedRecipe.summary = recipe.summary
        savedRecipe.readyInMinutes = Int16(recipe.readyInMinutes ?? 0)
        savedRecipe.servings = Int16(recipe.servings ?? 0)
        savedRecipe.sourceUrl = recipe.sourceUrl
        savedRecipe.isFavorite = true
        savedRecipe.savedDate = Date()
        savedRecipe.instructions = recipe.instructions
        savedRecipe.cuisines = recipe.cuisines?.joined(separator: ",")
        savedRecipe.dishTypes = recipe.dishTypes?.joined(separator: ",")
        
        save()
        print("✅ Recipe saved: \(recipe.title)")
    }
    
    // Delete a recipe
    func deleteRecipe(id: Int) {
        let fetchRequest: NSFetchRequest<SavedRecipe> = SavedRecipe.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", id)
        
        do {
            let results = try container.viewContext.fetch(fetchRequest)
            if let recipeToDelete = results.first {
                container.viewContext.delete(recipeToDelete)
                save()
                print("🗑️ Recipe deleted")
            }
        } catch {
            print("❌ Error deleting recipe: \(error)")
        }
    }
    
    // Fetch all saved recipes
    func fetchSavedRecipes() -> [SavedRecipe] {
        let fetchRequest: NSFetchRequest<SavedRecipe> = SavedRecipe.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \SavedRecipe.savedDate, ascending: false)]
        
        do {
            return try container.viewContext.fetch(fetchRequest)
        } catch {
            print("❌ Error fetching saved recipes: \(error)")
            return []
        }
    }
    
    // MARK: - Shopping List Operations
    
    // Fetch all shopping list items
    func fetchShoppingListItems() -> [ShoppingListItem] {
        let fetchRequest: NSFetchRequest<ShoppingListItem> = ShoppingListItem.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \ShoppingListItem.addedDate, ascending: true)]
        
        do {
            return try container.viewContext.fetch(fetchRequest)
        } catch {
            print("❌ Error fetching shopping list: \(error)")
            return []
        }
    }
    
    // Add item to shopping list
    func addShoppingListItem(name: String, amount: String? = nil, recipeId: Int64? = nil, recipeTitle: String? = nil) {
        let context = container.viewContext
        
        // Check if item already exists (avoid duplicates)
        let fetchRequest: NSFetchRequest<ShoppingListItem> = ShoppingListItem.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "name ==[c] %@", name)
        
        do {
            let existingItems = try context.fetch(fetchRequest)
            if let existingItem = existingItems.first {
                print("ℹ️ Shopping list item already exists: \(name)")
                return
            }
        } catch {
            print("⚠️ Error checking for existing item: \(error)")
        }
        
        // Create new item
        let item = ShoppingListItem(context: context)
        item.id = UUID()
        item.name = name
        item.amount = amount
        item.isChecked = false
        item.addedDate = Date()
        item.recipeId = recipeId ?? 0
        item.recipeTitle = recipeTitle
        
        save()
        print("✅ Added to shopping list: \(name)")
    }
    
    // Toggle shopping list item checked status
    func toggleShoppingListItem(_ item: ShoppingListItem) {
        item.isChecked.toggle()
        save()
        print("✅ Toggled item: \(item.name ?? "unknown") -> \(item.isChecked ? "checked" : "unchecked")")
    }
    
    // Delete shopping list item
    func deleteShoppingListItem(_ item: ShoppingListItem) {
        container.viewContext.delete(item)
        save()
        print("🗑️ Deleted shopping list item: \(item.name ?? "unknown")")
    }
    
    // Delete all checked items
    func deleteCheckedShoppingListItems() {
        let fetchRequest: NSFetchRequest<ShoppingListItem> = ShoppingListItem.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "isChecked == true")
        
        do {
            let checkedItems = try container.viewContext.fetch(fetchRequest)
            for item in checkedItems {
                container.viewContext.delete(item)
            }
            save()
            print("🗑️ Deleted \(checkedItems.count) checked items")
        } catch {
            print("❌ Error deleting checked items: \(error)")
        }
    }
    
    // Delete all shopping list items
    func clearShoppingList() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = ShoppingListItem.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try container.viewContext.execute(deleteRequest)
            save()
            print("🗑️ Shopping list cleared")
        } catch {
            print("❌ Error clearing shopping list: \(error)")
        }
    }
}
