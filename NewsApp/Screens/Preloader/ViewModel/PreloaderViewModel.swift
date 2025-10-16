//
//  PreloaderViewModel.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import Foundation
@MainActor
class PreloaderViewModel: ObservableObject {
    private let coordinator: Routing?
    
    init(coordinator: Routing? = nil) {
        self.coordinator = coordinator
    }
}

extension PreloaderViewModel {
    func showOnboarding() {
        coordinator?.goTo(.main)
    }
}
