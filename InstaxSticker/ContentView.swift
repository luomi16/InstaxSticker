//
//  ContentView.swift
//  InstaxSticker
//
//  Created by 罗蜜 on 1/16/26.
//

import SwiftUI
import SwiftData
import PhotosUI

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.timestamp, order: .reverse) private var items: [Item]

    // PhotosPicker selection
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationSplitView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        // Detail page
                        VStack {
                            InstaxCard(
                                imageData: item.imageData,
                                caption: item.timestamp.formatted(date: .numeric, time: .shortened),
                                imageHeight: 420
                            )
                            .padding(.top, 24)

                            Spacer()
                        }
                        .padding()
                        .navigationTitle("Photo")
                    } label: {
                        // Home list row
                        InstaxCard(
                            imageData: item.imageData,
                            caption: item.timestamp.formatted(date: .numeric, time: .shortened),
                            imageHeight: 160
                        )
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("Instax Stickers")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }

                ToolbarItem {
                    PhotosPicker(
                        selection: $selectedPhoto,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label("Add Photo", systemImage: "plus")
                    }
                }
            }
            .onChange(of: selectedPhoto) { _, newValue in
                guard let newValue else { return }
                addItem(from: newValue)
            }

        } detail: {
            Text("Select a photo")
                .foregroundStyle(.secondary)
        }
    }

    /// Insert a new Item from a picked photo.
    private func addItem(from pickerItem: PhotosPickerItem) {
        Task {
            do {
                // Load image as Data
                if let data = try await pickerItem.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        withAnimation {
                            let newItem = Item(imageData: data)
                            modelContext.insert(newItem)
                        }
                    }
                }
            } catch {
                // You can replace this with an alert/toast later
                print("Failed to load photo: \(error)")
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
