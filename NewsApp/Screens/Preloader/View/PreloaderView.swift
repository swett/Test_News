//
//  PreloaderView.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import SwiftUI

struct PreloaderView: View {
    @ObservedObject var viewModel: PreloaderViewModel
    @State private var showSpinner = false
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.theme.color000000
                .ignoresSafeArea(.all)
            VStack {
                Spacer()
                if showSpinner {
                    ScalingBars()
                        .padding(.bottom, 15)
                        
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showSpinner = true  // Delay spinner appearance
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                viewModel.showOnboarding()
            }
        }
    }
}

#Preview {
    PreloaderView(viewModel: PreloaderViewModel())
}
