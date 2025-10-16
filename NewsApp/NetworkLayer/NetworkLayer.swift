//
//  NetworkLayer.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import Foundation
import Combine

/// Thin, testable service for NewsAPI.org "everything" endpoint
protocol NewsAPIServiceProtocol {
    func searchEverything(
        q: String?,
        qInTitle: String?,
        sources: String?,
        domains: String?,
        sortBy: String?,
        from: Date?,
        to: Date?,
        language: String?,
        page: Int,
        pageSize: Int
    ) -> AnyPublisher<PagedArticles, Error>
}

final class NewsAPIService: NewsAPIServiceProtocol {
    // NOTE: You provided keys. Keep them in secure storage for real apps.
    private let apiKey = "40d7950035344f2c9d0446bb55126056"
    private let session: URLSession
    private let baseURL = URL(string: "https://newsapi.org/v2/everything")!
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func searchEverything(
        q: String?,
        qInTitle: String? = nil,
        sources: String? = nil,
        domains: String? = nil,
        sortBy: String? = nil,
        from: Date? = nil,
        to: Date? = nil,
        language: String? = nil,
        page: Int,
        pageSize: Int = 100
    ) -> AnyPublisher<PagedArticles, Error> {
        
        guard [q, qInTitle, sources, domains].contains(where: { ($0?.isEmpty == false) }) else {
            return Fail(error: ValidationError.missingQuery).eraseToAnyPublisher()
        }
        
        var comps = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        var queryItems: [URLQueryItem] = []
        func add(_ name: String, _ value: String?) {
            if let v = value, !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                queryItems.append(URLQueryItem(name: name, value: v))
            }
        }
        add("q", q)
        add("qInTitle", qInTitle)
        add("sources", sources)
        add("domains", domains)
        add("sortBy", sortBy)
        if let from { add("from", ISO8601DateFormatter.api.string(from: from)) }
        if let to { add("to", ISO8601DateFormatter.api.string(from: to)) }
        add("language", language)
        add("page", String(page))
        add("pageSize", String(pageSize))
        comps.queryItems = queryItems
        
        var request = URLRequest(url: comps.url!)
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")
        request.httpMethod = "GET"
        
        let decoder = JSONDecoder()
        // ↓ Optional now because `publishedAt` is String in your Article
        // decoder.dateDecodingStrategy = .formatted(ISO8601DateFormatter.apiDateTime)
        
        return session.dataTaskPublisher(for: request)
            .tryMap { output -> Data in
                if let http = output.response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                    throw APIError.http(code: http.statusCode, body: String(data: output.data, encoding: .utf8))
                }
                return output.data
            }
            .decode(type: NewsResponse.self, decoder: decoder)
            .map { resp in
                // <- use resp.articles directly
                PagedArticles(
                    apiPage: page,
                    pageSize: pageSize,
                    totalResults: resp.totalResults,
                    articles: resp.articles
                )
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - Helpers & Errors

enum ValidationError: LocalizedError {
    case missingQuery
    var errorDescription: String? {
        switch self {
        case .missingQuery:
            return "Add at least one of: q, qInTitle, sources, domains."
        }
    }
}

enum APIError: LocalizedError {
    case http(code: Int, body: String?)
    var errorDescription: String? {
        switch self {
        case let .http(code, body): return "HTTP \(code): \(body ?? "Unknown error")"
        }
    }
}

extension ISO8601DateFormatter {
    static let api: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        return f
    }()
    static let apiDateTime: DateFormatter = {
        // NewsAPI uses RFC3339-like "yyyy-MM-dd'T'HH:mm:ssZ"
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        return f
    }()
}
