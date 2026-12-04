//
//  ArticleDetailView.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI
import SafariServices

struct ArticleDetailView: View {
    let article: Article
    @State private var showsSafari = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                AsyncImage(url: article.urlToImage) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                Text(article.title)
                    .font(.title2.bold())

                HStack {
                    Text(article.source.name)
                    Spacer()
                    Text(article.publishedAt, style: .date)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                if let description = article.description {
                    Text(description)
                        .font(.body)
                }

                if let content = article.content {
                    Text(content)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                Button("Читати повністю") { showsSafari = true }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                FavoriteButton(article: article)
            }
        }
        .sheet(isPresented: $showsSafari) {
            SafariView(url: article.url).ignoresSafeArea()
        }
    }
}

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
