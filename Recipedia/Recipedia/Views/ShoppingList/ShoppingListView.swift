//
//  ShoppingListView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI
import CoreData

struct ShoppingListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    // Fetch shopping list items from Core Data
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ShoppingListItem.addedDate, ascending: true)],
        animation: .default)
    private var items: FetchedResults<ShoppingListItem>
    
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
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
                            
                            Image(systemName: "cart.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.recipePrimary)
                        }
                        
                        Text("Shopping List Empty")
                            .font(.title3)
                            .fontWeight(.semibold)
                        
                        Text("Add ingredients from recipes")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Button {
                            showingAddSheet = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: Constants.Icons.add)
                                Text("Add Item")
                            }
                            .font(.system(size: 15, weight: .semibold))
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
                        
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(items) { item in
                            ShoppingItemRow(item: item) {
                                toggleItem(item)
                            }
                        }
                        .onDelete(perform: deleteItems)
                        .listRowBackground(Color.recipeSecondaryBg)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Shopping List")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: Constants.Icons.add)
                            .foregroundColor(.recipePrimary)
                            .fontWeight(.semibold)
                    }
                }
                
                if !items.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            Button {
                                clearCheckedItems()
                            } label: {
                                Label("Clear Checked", systemImage: "checkmark.circle")
                            }
                            
                            Button(role: .destructive) {
                                clearAllItems()
                            } label: {
                                Label("Clear All", systemImage: "trash")
                            }
                        } label: {
                            Text("Clear")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.recipePrimary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddItemSheet(isPresented: $showingAddSheet)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func toggleItem(_ item: ShoppingListItem) {
        withAnimation(.spring(response: 0.3)) {
            PersistenceController.shared.toggleShoppingListItem(item)
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let item = items[index]
                PersistenceController.shared.deleteShoppingListItem(item)
            }
        }
    }
    
    private func clearCheckedItems() {
        withAnimation {
            PersistenceController.shared.deleteCheckedShoppingListItems()
        }
    }
    
    private func clearAllItems() {
        withAnimation {
            PersistenceController.shared.clearShoppingList()
        }
    }
}

// MARK: - Shopping Item Row
struct ShoppingItemRow: View {
    @ObservedObject var item: ShoppingListItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(item.isChecked ? Color.green : Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    
                    if item.isChecked {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.green)
                    }
                }
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name ?? "Unknown Item")
                    .font(.body)
                    .foregroundColor(item.isChecked ? .secondary : .primary)
                    .strikethrough(item.isChecked)
                
                // Show amount if available
                if let amount = item.amount, !amount.isEmpty {
                    Text(amount)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Show which recipe it's from
                if let recipeTitle = item.recipeTitle, !recipeTitle.isEmpty {
                    Text("From: \(recipeTitle)")
                        .font(.caption2)
                        .foregroundColor(.recipePrimary.opacity(0.7))
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Add Item Sheet
struct AddItemSheet: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var isPresented: Bool
    @State private var itemName = ""
    @State private var itemAmount = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Item name", text: $itemName)
                        .font(.body)
                    
                    TextField("Amount (optional)", text: $itemAmount)
                        .font(.body)
                }
                
                Section {
                    Button("Add Item") {
                        addItem()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.recipePrimary)
                    .disabled(itemName.isEmpty)
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.recipePrimary)
                }
            }
        }
    }
    
    private func addItem() {
        if !itemName.isEmpty {
            let amount = itemAmount.isEmpty ? nil : itemAmount
            PersistenceController.shared.addShoppingListItem(
                name: itemName,
                amount: amount
            )
            isPresented = false
        }
    }
}

#Preview {
    ShoppingListView()
        .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
}
