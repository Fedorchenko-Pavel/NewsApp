//
//  Article.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import Foundation

struct Source: Codable, Hashable {
    let id: String?
    let name: String
}

struct Article: Codable, Identifiable, Hashable {
    var id: String { url.absoluteString }
    let source: Source
    let author: String?
    let title: String
    let description: String?
    let url: URL
    let urlToImage: URL?
    let publishedAt: Date
    let content: String?
}

struct NewsResponse: Codable {
    let status: String
    let totalResults: Int
    let articles: [Article]
}
