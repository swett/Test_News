//
//  ScalingBars.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//


import SwiftUI

struct ScalingBars: View {
    @State private var scale = false
    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<5) { i in
                RoundedRectangle(cornerRadius: 5)
                    .foregroundStyle(Color.theme.colorCF0F47)
                    .frame(width: 8, height: 30)
                    .scaleEffect(scale ? 1 : 0.5, anchor: .bottom)
                    .animation(Animation.easeInOut(duration: 0.5).repeatForever().delay(Double(i) * 0.1))
            }
        }
        .onAppear { scale.toggle() }
    }
}
