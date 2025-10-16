//
//  ArticleCell.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//

import SwiftUI
import SDWebImageSwiftUI
struct ArticleCell: View {
    let article: Article
    let onTap: () -> Void
    var body: some View {
        Button {
            onTap()
        } label: {
            VStack(alignment: .leading, spacing: 15) {
                WebImage(url: URL(string: article.urlToImage ?? ""))
                    .resizable()
                    .scaledToFill()
                    .frame(height: 90)
                    .cornerRadius(20)
                Text(article.title)
                    .foregroundStyle(Color.theme.colorCF0F47)
                    .font(.system(size: 20, weight: .semibold))
                    .multilineTextAlignment(.leading)
                HStack {
                    Text(article.description ?? "")
                        .foregroundStyle(Color.theme.colorFF0B55)
                        .font(.system(size: 14, weight: .regular))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Spacer()
                }
            }
            .padding(.all, 16)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .foregroundStyle(Color.theme.colorFFDEDE)
            )

        }
    }
}

#Preview {
    ArticleCell(article: Article(source: SourceDTO(id: "", name: ""), author: "Jess Weatherbed", title: "Apple TV Plus is being rebranded to… Apple TV", description: "The Apple TV Plus streaming service is being rebranded with a “vibrant new identity,” according to the Cupertino company, and is “now simply Apple TV.” The announcement was briefly mentioned at the bottom of Apple’s latest press release regarding the December…", url: "https://www.theverge.com/news/798857/apple-tv-plus-rebrand-streaming-service", urlToImage: "https://platform.theverge.com/wp-content/uploads/sites/2/2025/08/acastro_STK069_appleTVPlus_04-1.jpg?quality=90&strip=all&crop=0%2C10.732984293194%2C100%2C78.534031413613&w=1200", publishedAt: "", content: ""), onTap: {})
}
