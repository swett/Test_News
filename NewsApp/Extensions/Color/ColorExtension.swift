//
//  ColorExtension.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import Foundation

import SwiftUI

extension Color {
    init(hex: String) {
        var cleanHexCode = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        cleanHexCode = cleanHexCode.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        
        Scanner(string: cleanHexCode).scanHexInt64(&rgb)
        
        let redValue = Double((rgb >> 16) & 0xFF) / 255.0
        let greenValue = Double((rgb >> 8) & 0xFF) / 255.0
        let blueValue = Double(rgb & 0xFF) / 255.0
        self.init(red: redValue, green: greenValue, blue: blueValue)
    }
}

extension Color {
    static let theme = ColorTheme()
}


struct ColorTheme {
    let colorFFFFFF = Color(hex: "#FFFFFF")
    let color000000 = Color(hex: "#000000")
    let colorCF0F47 = Color(hex: "#CF0F47")
    let colorFF0B55 = Color(hex: "#FF0B55")
    let colorFFDEDE = Color(hex: "#FFDEDE")
}
