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
    // Computed property only (OK in an extension)
    private var cells: some View {
        CollectionLoadingView(loadingState: viewModel.loadingState) { items in
            ScrollView {
                LazyVStack(spacing: 12) {
                    // If Article is Identifiable: ForEach(items)
                    // If not, use the id: variant below:
                    ForEach(items /* or: , id: \.url */) { article in
                        ArticleCell(article: article) {
                           
                            viewModel.showBrowser(url: article.url)
                            
                        }
                        .onAppear {
                            viewModel.loadMoreIfNeeded(currentItem: article)
                        }

                        Divider()
                    }

                    // Optional: show a spinner only when we’re actually fetching the next API page
                    if viewModel.showingArticles.count < viewModel.totalResults,
                       viewModel.showingArticles.count % 10 == 0 {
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
                    viewModel.searchText = viewModel.searchText
                }
                .padding(.top, 8)
            }
            .padding(.top, 40)
        }
    }
}

