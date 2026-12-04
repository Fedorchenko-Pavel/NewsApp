//
//  FavoritesView.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI
import CoreData

struct FavoritesView: View {
    private static let pageSize = 20

    @Environment(\.managedObjectContext) private var viewContext
    @State private var storageError: String?
    @State private var visibleCount = FavoritesView.pageSize
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FavoriteArticle.publishedAt, ascending: false)],
        animation: .default)
    private var favorites: FetchedResults<FavoriteArticle>

    private var visibleFavorites: [FavoriteArticle] {
        Array(favorites.prefix(visibleCount))
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(visibleFavorites) { item in
                    Group {
                        if let article = item.asArticle {
                            ArticleRowView(article: article)
                        } else {
                            Text(item.title ?? "Новина недоступна")
                        }
                    }
                    .onAppear {
                        if item == visibleFavorites.last, visibleCount < favorites.count {
                            visibleCount += Self.pageSize
                        }
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .listStyle(.plain)
            .overlay {
                if favorites.isEmpty {
                    Text("Обраних новин немає")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Обране")
            .toolbar {
                EditButton()
            }
            .navigationDestination(for: Article.self) { article in
                ArticleDetailView(article: article)
            }
            .refreshable {
                visibleCount = Self.pageSize
                viewContext.refreshAllObjects()
            }
            .alert("Помилка обраного", isPresented: Binding(
                get: { storageError != nil },
                set: { if !$0 { storageError = nil } }
            )) {
                Button("OK", role: .cancel) { storageError = nil }
            } message: {
                Text(storageError ?? "")
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        let items = visibleFavorites
        withAnimation {
            offsets.map { items[$0] }.forEach(viewContext.delete)
            do {
                try viewContext.save()
            } catch {
                viewContext.rollback()
                storageError = error.localizedDescription
            }
        }
    }
}

private extension FavoriteArticle {
    var asArticle: Article? {
        guard let urlString = url, let url = URL(string: urlString),
              let title, let publishedAt else {
            return nil
        }
        return Article(
            source: Source(id: nil, name: sourceName ?? ""),
            author: nil,
            title: title,
            description: articleDescription,
            url: url,
            urlToImage: urlToImage.flatMap(URL.init(string:)),
            publishedAt: publishedAt,
            content: content
        )
    }
}
