//
//  NetworkService.swift
//  NewsApp
//
//  Created by Admin on 03.12.2026.
//

import Foundation
import Alamofire

final class NetworkService {
    static let shared = NetworkService()

    private let apiKey = Bundle.main.object(forInfoDictionaryKey: "NEWS_API_KEY") as? String ?? ""
    private let baseURL = "https://newsapi.org/v2/"
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private init() {}

    func fetchNews(query: String?, category: NewsCategory?, page: Int, pageSize: Int) async throws -> NewsResponse {
        var parameters: [String: String] = [
            "page": String(page),
            "pageSize": String(pageSize)
        ]
        let endpoint: String
        if let category {
            endpoint = "top-headlines"
            parameters["category"] = category.rawValue
            parameters["country"] = "us"
        } else if let query, !query.isEmpty {
            endpoint = "everything"
            parameters["q"] = query
            parameters["sortBy"] = "publishedAt"
        } else {
            endpoint = "top-headlines"
            parameters["country"] = "us"
        }

        let data = try await AF.request(baseURL + endpoint,
                                        parameters: parameters,
                                        headers: ["X-Api-Key": apiKey])
            .validate()
            .serializingData(automaticallyCancelling: true)
            .value
        return try decoder.decode(NewsResponse.self, from: data)
    }
}
