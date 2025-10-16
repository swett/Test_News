//
//  ContentView.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var router: AppRouter
    
    init() {
        let router = AppRouter()
        _router = StateObject(wrappedValue: router)
    }
    var body: some View {
        Group {
            switch router.currentFlow {
            case .launch:
                NavigationStack(path: $router.flowPath) {
                    PreloaderView(viewModel: PreloaderViewModel(coordinator: router))
                        .navigationDestination(for: FlowDestination.self) { _ in /*destinationView(for: $0)*/
                        }
                }
            case .main:
                NavigationStack(path: $router.flowPath) {
                    NewsView(viewModel: NewsSearchViewModel())
                        .navigationDestination(for: FlowDestination.self) { destination in
//                            destinationView(for: destination) // for frilling down the screens
                        }
                }
            }
        }
    }
    @ViewBuilder
    private func destinationView(for destination: FlowDestination) -> some View {
        
    }
}

#Preview {
    ContentView()
}
