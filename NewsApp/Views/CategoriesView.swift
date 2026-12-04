//
//  CategoriesView.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI

struct CategoriesView: View {
    @State private var viewModel = NewsViewModel(category: .general)
    @State private var selectedCategory: NewsCategory = .general

    var body: some View {
        NavigationStack {
            ArticleListView(viewModel: viewModel) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(NewsCategory.allCases) { category in
                            Button {
                                selectedCategory = category
                                Task { await viewModel.selectCategory(category) }
                            } label: {
                                Text(category.title)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedCategory == category ? Color.blue : Color.gray.opacity(0.2))
                                    .foregroundStyle(selectedCategory == category ? Color.white : Color.primary)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .listRowSeparator(.hidden)
            }
            .navigationTitle("Категорії")
            .task { await viewModel.loadIfNeeded() }
        }
    }
}
