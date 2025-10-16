//
//  PageArticles.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import Foundation

struct PagedArticles {
    let apiPage: Int              // 1-based page of API
    let pageSize: Int             // requested per API page (we’ll use 100)
    let totalResults: Int
    let articles: [Article]
    var totalApiPages: Int {
        max(1, Int(ceil(Double(totalResults) / Double(pageSize))))
    }
}
