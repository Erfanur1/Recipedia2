//
//  InstructionsView.swift
//  Recipedia
//
//  Created by Recipedia Team on 2025-10-15.
//

import SwiftUI

struct InstructionsView: View {
    let instructions: String
    
    private var steps: [String] {
        // Split instructions by newlines or numbered steps
        let lines = instructions.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return lines
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Instructions")
                .font(.headline)
            
            if steps.isEmpty {
                Text("No instructions available")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        InstructionStep(number: index + 1, instruction: step)
                    }
                }
            }
        }
    }
}

// MARK: - Instruction Step
struct InstructionStep: View {
    let number: Int
    let instruction: String
    @State private var isCompleted = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Step number
            ZStack {
                Circle()
                    .fill(
                        isCompleted ?
                        LinearGradient(
                            colors: [Color.green, Color.green.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            colors: [Color.recipePrimary, Color.recipeAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 36, height: 36)
                    .shadow(color: isCompleted ? Color.green.opacity(0.3) : Color.recipePrimary.opacity(0.3), radius: 4, x: 0, y: 2)
                
                if isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .bold))
                } else {
                    Text("\(number)")
                        .foregroundColor(.white)
                        .font(.system(size: 15, weight: .bold))
                }
            }
            .onTapGesture {
                withAnimation(.spring(response: 0.3)) {
                    isCompleted.toggle()
                }
            }
            
            // Instruction text
            Text(instruction)
                .font(.body)
                .foregroundColor(isCompleted ? .secondary : .primary)
                .strikethrough(isCompleted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(Color.recipeSecondaryBg)
        .cornerRadius(12)
    }
}

#Preview {
    InstructionsView(instructions: Recipe.mock.instructions ?? "")
        .padding()
}
