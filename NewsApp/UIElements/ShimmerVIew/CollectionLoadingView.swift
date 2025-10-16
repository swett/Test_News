//
//  CollectionLoadingView.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//


import Foundation
import SwiftUI

public struct CollectionLoadingView<Item, Content: View, EmptyView: View, ErrorView: View>: View {
  private let fade = AnyTransition.opacity.animation(Animation.linear(duration: 0.5))
  private let state: CollectionLoadingState<[Item]>
  private let makeContent: ([Item]) -> Content
  private let makeEmpty: () -> EmptyView
  private let makeError: (Error) -> ErrorView
  public init(
    loadingState: CollectionLoadingState<[Item]>,
    @ViewBuilder content: @escaping ([Item]) -> Content,
    @ViewBuilder empty: @escaping () -> EmptyView,
    @ViewBuilder error: @escaping (Error) -> ErrorView
  ) {
    state = loadingState
    makeContent = content
    makeEmpty = empty
    makeError = error
  }
  public var body: some View {
    switch state {
    case let .loading(placeholders):
        ScrollView {
            VStack(spacing: 20) {
                ForEach(0..<5, id: \.self) {
                    index in
                    ArticleCell(article: Article.placeHolder, onTap: {})
                        .redacted(reason: .placeholder)
                        .shimmer()
                    
                }
            }
        }
        .disabled(true)
        .transition(fade)
    case let .loaded(items):
      makeContent(items)
        .transition(fade)
    case .empty:
      makeEmpty()
        .transition(fade)
    case let .error(error):
      makeError(error)
        .transition(fade)
    }
  }
}
