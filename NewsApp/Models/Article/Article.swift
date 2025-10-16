//
//  Article.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import Foundation

struct Article: Decodable {
    let source: SourceDTO
    let author: String?
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let publishedAt: String
    let content: String?
}

extension Article {
    var publishedAtDate: Date? {
        ISO8601DateFormatter.apiDateTime.date(from: publishedAt)
    }
    
    static let placeHolder = Article(source: SourceDTO(id: "", name: ""), author: "", title: "", description: "", url: "", urlToImage: "", publishedAt: "", content: "")
}

extension Article: Identifiable, Hashable {
    // Use the article URL as a stable identity
    var id: String { url }
}

struct SourceDTO: Decodable, Hashable {
    let id: String?
    let name: String
}
