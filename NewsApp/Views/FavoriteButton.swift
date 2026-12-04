//
//  FavoriteButton.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI
import CoreData

struct FavoriteButton: View {
    let article: Article
    @Environment(\.managedObjectContext) private var viewContext
    @State private var saveError: String?
    @FetchRequest private var favorites: FetchedResults<FavoriteArticle>

    init(article: Article) {
        self.article = article
        _favorites = FetchRequest(
            entity: FavoriteArticle.entity(),
            sortDescriptors: [],
            predicate: NSPredicate(format: "url == %@", article.url.absoluteString)
        )
    }

    private var isFavorite: Bool { !favorites.isEmpty }

    var body: some View {
        Button(action: toggle) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(isFavorite ? Color.red : Color.gray)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(isFavorite ? "Видалити з обраного" : "Додати до обраного")
        .alert("Не вдалося зберегти обране", isPresented: Binding(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("OK", role: .cancel) { saveError = nil }
        } message: {
            Text(saveError ?? "")
        }
    }

    private func toggle() {
        if let existing = favorites.first {
            viewContext.delete(existing)
        } else {
            let favorite = FavoriteArticle(context: viewContext)
            favorite.id = UUID()
            favorite.title = article.title
            favorite.articleDescription = article.description
            favorite.url = article.url.absoluteString
            favorite.urlToImage = article.urlToImage?.absoluteString
            favorite.publishedAt = article.publishedAt
            favorite.sourceName = article.source.name
            favorite.content = article.content
        }
        do {
            try viewContext.save()
        } catch {
            viewContext.rollback()
            saveError = error.localizedDescription
        }
    }
}
