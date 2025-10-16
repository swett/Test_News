//
//  NewsViewModel.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import Foundation
import Combine

@MainActor
final class NewsSearchViewModel: ObservableObject {
    // Input
    @Published var searchText: String = ""
    @Published var setUrl: String = ""
    @Published var isShoweBrowser: Bool = false
    // Output
    @Published var loadingState: CollectionLoadingState<[Article]> = .loading(placeholder: [])
    @Published var showingArticles: [Article] = [] // UI shows 10 at a time
    
    // Pagination config
    private let apiPageSize = 100     // fetch 100 per server page
    private let uiBatchSize = 10      // reveal 10 per step
    private var currentAPIServerPage = 0
    private var totalApiPages = 1
    private var totalResults = 0
    
    // Storage
    private var allFetchedArticles: [Article] = [] // grows by 100
    private var currentUIShownCount = 0            // grows by 10
    
    private let service: NewsAPIServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(service: NewsAPIServiceProtocol = NewsAPIService()) {
        self.service = service
        bind()
    }
    
    private func bind() {
        // Debounce user typing and trigger a new search
        $searchText
            .removeDuplicates()
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .sink { [weak self] text in
                self?.startNewSearch(query: text)
            }
            .store(in: &cancellables)
    }
    
    private func startNewSearch(query: String) {
        resetPagination()
        
        // NewsAPI needs at least one of q|qInTitle|sources|domains. We’ll use q from the search bar.
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            loadingState = .empty
            return
        }
        
        // Build lightweight placeholders matching your simplified Article
        let placeholderArticle = Article(
            source: SourceDTO(id: nil, name: "Loading…"),
            author: nil,
            title: "Loading…",
            description: nil,
            url: "https://example.com",
            urlToImage: nil,
            publishedAt: "1970-01-01T00:00:00Z",
            content: nil
        )
        loadingState = .loading(placeholder: Array(repeating: placeholderArticle, count: 5))
        
        // Fetch first API page (100)
        fetchApiPage(1, query: query)
    }
    
    private func fetchApiPage(_ page: Int, query: String) {
        currentAPIServerPage = page
        
        service.searchEverything(
            q: query,
            qInTitle: nil,
            sources: nil,
            domains: nil,
            sortBy: "publishedAt",
            from: nil,
            to: nil,
            language: nil,
            page: page,
            pageSize: apiPageSize
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            if case let .failure(error) = completion {
                self.loadingState = .error(error)
            }
        } receiveValue: { [weak self] pageData in
            guard let self = self else { return }
            self.totalResults = pageData.totalResults
            self.totalApiPages = pageData.totalApiPages
            self.allFetchedArticles.append(contentsOf: pageData.articles)
            self.revealMoreUIIfPossible() // show first 10 now
        }
        .store(in: &cancellables)
    }
    
    /// Show +10 more items if we have them; else try to fetch the next API page of 100.
    func loadMoreIfNeeded(currentItem: Article?) {
        guard let currentItem = currentItem else { return }
        guard let idx = showingArticles.firstIndex(of: currentItem) else { return }
        
        let threshold = max(showingArticles.count - 3, 0)
        if idx >= threshold {
            revealMoreUIIfPossible()
        }
    }
    
    private func revealMoreUIIfPossible() {
        let canShowMoreFromCache = currentUIShownCount < allFetchedArticles.count
        if canShowMoreFromCache {
            let nextCount = min(allFetchedArticles.count, currentUIShownCount + uiBatchSize)
            currentUIShownCount = nextCount
            showingArticles = Array(allFetchedArticles.prefix(currentUIShownCount))
            loadingState = showingArticles.isEmpty ? .empty : .loaded(content: showingArticles)
            return
        }
        
        // We showed all from current 100; fetch next 100 if available
        if currentAPIServerPage < totalApiPages {
            fetchApiPage(currentAPIServerPage + 1, query: searchText)
        } else {
            // no more data
            loadingState = showingArticles.isEmpty ? .empty : .loaded(content: showingArticles)
        }
    }
    
    private func resetPagination() {
        currentAPIServerPage = 0
        totalApiPages = 1
        totalResults = 0
        allFetchedArticles.removeAll()
        showingArticles.removeAll()
        currentUIShownCount = 0
    }
    
    func showBrowser(url: String) {
        setUrl = url
        isShoweBrowser = true
    }
}
