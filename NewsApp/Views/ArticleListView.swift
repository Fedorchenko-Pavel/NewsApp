//
//  ArticleListView.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI

struct ArticleListView<Header: View>: View {
    let viewModel: NewsViewModel
    private let header: Header

    init(viewModel: NewsViewModel, @ViewBuilder header: () -> Header) {
        self.viewModel = viewModel
        self.header = header()
    }

    var body: some View {
        List {
            header

            ForEach(viewModel.articles) { article in
                ArticleRowView(article: article)
                    .onAppear {
                        if article.id == viewModel.articles.last?.id {
                            Task { await viewModel.loadNextPage() }
                        }
                    }
            }

            footer
        }
        .listStyle(.plain)
        .refreshable { await viewModel.refresh() }
        .overlay {
            if viewModel.isLoading && viewModel.articles.isEmpty {
                ProgressView()
            }
        }
        .navigationDestination(for: Article.self) { article in
            ArticleDetailView(article: article)
        }
    }

    @ViewBuilder
    private var footer: some View {
        if let error = viewModel.errorMessage {
            VStack(spacing: 8) {
                Text(error)
                    .foregroundStyle(.secondary)
                Button("Спробувати ще раз") {
                    Task { await viewModel.retry() }
                }
                .buttonStyle(.borderless)
            }
            .frame(maxWidth: .infinity)
        } else if viewModel.isLoading && !viewModel.articles.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity)
        } else if !viewModel.isLoading && viewModel.articles.isEmpty {
            Text("Новин не знайдено")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
        }
    }
}

extension ArticleListView where Header == EmptyView {
    init(viewModel: NewsViewModel) {
        self.init(viewModel: viewModel) { EmptyView() }
    }
}
