//
//  NewsViewModel.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import Foundation
import Observation
import Alamofire

@MainActor
@Observable
final class NewsViewModel {
    static let pageSize = 20
    static let maxResults = 100

    private(set) var articles: [Article] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private var currentPage = 0
    private var query: String?
    private var category: NewsCategory?
    private var hasMore = true
    private var generation = 0
    private let service: NetworkService

    init(category: NewsCategory? = nil, service: NetworkService? = nil) {
        self.category = category
        self.service = service ?? .shared
    }

    func loadIfNeeded() async {
        guard articles.isEmpty, !isLoading else { return }
        await refresh()
    }

    func search(query newQuery: String) async {
        let trimmed = newQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = trimmed.isEmpty ? nil : trimmed
        guard normalized != query || category != nil || errorMessage != nil else { return }
        query = normalized
        category = nil
        reset()
        await refresh()
    }

    func selectCategory(_ newCategory: NewsCategory) async {
        guard newCategory != category || query != nil else { return }
        category = newCategory
        query = nil
        reset()
        await refresh()
    }

    func refresh() async {
        generation += 1
        await load(page: 1)
    }

    func loadNextPage() async {
        guard !isLoading, hasMore, currentPage > 0 else { return }
        await load(page: currentPage + 1)
    }

    func retry() async {
        if articles.isEmpty {
            await refresh()
        } else {
            await loadNextPage()
        }
    }

    private func reset() {
        articles = []
        currentPage = 0
        hasMore = true
    }

    private func load(page: Int) async {
        let token = generation
        isLoading = true
        errorMessage = nil
        defer {
            if token == generation { isLoading = false }
        }
        do {
            let response = try await service.fetchNews(query: query,
                                                       category: category,
                                                       page: page,
                                                       pageSize: Self.pageSize)
            guard token == generation else { return }
            if page == 1 {
                articles = unique(response.articles, excluding: [])
            } else {
                articles.append(contentsOf: unique(response.articles, excluding: Set(articles.map(\.id))))
            }
            currentPage = page
            let total = min(response.totalResults, Self.maxResults)
            hasMore = response.articles.count == Self.pageSize && page * Self.pageSize < total
        } catch {
            guard token == generation, !isCancellation(error) else { return }
            errorMessage = error.localizedDescription
        }
    }

    private func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        if let afError = error.asAFError, afError.isExplicitlyCancelledError { return true }
        if let urlError = error as? URLError, urlError.code == .cancelled { return true }
        return false
    }

    private func unique(_ items: [Article], excluding existing: Set<String>) -> [Article] {
        var ids = existing
        return items.filter { ids.insert($0.id).inserted }
    }
}
