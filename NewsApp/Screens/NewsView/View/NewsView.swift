//
//  NewsView.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import SwiftUI

struct NewsView: View {
    @ObservedObject var viewModel: NewsSearchViewModel
    var body: some View {
        ZStack(alignment: .top) {
            Color.theme.color000000
                .ignoresSafeArea(.all)
            VStack {
                searchBar
                cells
            }
        }
        .fullScreenCover(isPresented: $viewModel.isShoweBrowser) {
            BrowserView(urlString: viewModel.setUrl)
        }
    }
}

#Preview {
    NewsView(viewModel: NewsSearchViewModel())
}


extension NewsView {
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color.black.opacity(0.7))
            TextField("", text: $viewModel.searchText)
                .font(.system(size: 16))
                .foregroundStyle(Color.black)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .placeholder(when: viewModel.searchText.isEmpty) {
                    HStack {
                        Text("Search...")
                            .foregroundStyle(Color.black.opacity(0.5))
                            .font(.system(size: 16))
                    }
                }
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.black.opacity(0.5))
                }
            }
        }
        .padding(.vertical, 13)
        .padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 38)
            .foregroundStyle(Color.theme.colorFFDEDE)
        )
        .padding(.horizontal, 16)
    }
}


extension NewsView {
    private var cells some View {
        CollectionLoadingView(loadingState: viewModel.loadingState) { items in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(items) { article in
                        ArticleCell(article: article) {
                            // open detail / Safari
                            if let url = URL(string: article.url) {
                                viewModel.showBrowser(url: url)
                            }
                        }
                        .onAppear {
                            viewModel.loadMoreIfNeeded(currentItem: article)
                        }
                        Divider()
                    }
                    // "Load more" spinner when we’re about to fetch another API page
                    if items.count < viewModel.showingArticles.count || items.count % 10 == 0 {
                        ProgressView().padding(.vertical, 16)
                    }
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        } empty: {
            VStack(spacing: 8) {
                Text("Type a query to search news.")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Text("Use keywords in the search bar above.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)
        } error: { error in
            VStack(spacing: 8) {
                Text("Failed to load news")
                    .font(.headline)
                Text(error.localizedDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Button("Retry") {
                    // simply re-run by assigning same text to trigger bind
                    viewModel.searchText = viewModel.searchText
                }
                .padding(.top, 8)
            }
            .padding(.top, 40)
        }
    }
}

