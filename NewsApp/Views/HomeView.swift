//
//  HomeView.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import SwiftUI

struct HomeView: View {
    @State private var viewModel = NewsViewModel()
    @State private var searchText = ""
    @State private var searchDelayTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ArticleListView(viewModel: viewModel)
                .navigationTitle("Головна")
                .searchable(text: $searchText, prompt: "Пошук новин")
                .onSubmit(of: .search) {
                    searchDelayTask?.cancel()
                    Task { await viewModel.search(query: searchText) }
                }
                .onChange(of: searchText) { _, newValue in
                    searchDelayTask?.cancel()
                    searchDelayTask = Task {
                        if !newValue.isEmpty {
                            do {
                                try await Task.sleep(for: .milliseconds(400))
                            } catch {
                                return
                            }
                        }
                        guard !Task.isCancelled else { return }
                        Task { await viewModel.search(query: newValue) }
                    }
                }
                .onDisappear { searchDelayTask?.cancel() }
                .task { await viewModel.loadIfNeeded() }
        }
    }
}
