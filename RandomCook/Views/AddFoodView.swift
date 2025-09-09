//
//  AddFoodView.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI
import PhotosUI

struct AddFoodView: View {
    @State private var name: String = ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @FocusState private var isNameFocused: Bool
    
    let onAdd: (_ name: String, _ imageData: Data?) -> Void
    
    var body: some View {
        HStack(spacing: 10) {
            TextField("enter_food".localized(), text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($isNameFocused)
                .submitLabel(.done)
                .onSubmit(submitIfValid)
            
            PhotosPicker(selection: $selectedItem, matching: .images) {
                Image(systemName: selectedImageData == nil ? "photo" : "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(selectedImageData == nil ? .blue : .green)
            }
            // iOS 17+ zero-parameter form
            .onChange(of: selectedItem) {
                guard let selectedItem else { return }
                Task {
                    if let data = try? await selectedItem.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
            
            Button(action: submitIfValid) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal)
        // Keyboard toolbar with a Done button
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isNameFocused = false }
            }
        }
    }
    
    // MARK: - Actions
    private func submitIfValid() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isNameFocused = false
        onAdd(trimmed, selectedImageData)
        name = ""
        selectedImageData = nil
        selectedItem = nil
    }
}
