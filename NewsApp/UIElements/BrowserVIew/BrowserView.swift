//
//  BrowserView.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//


import SwiftUI

struct BrowserView: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(\.openURL) private var openURL
  
  @StateObject var viewModel: BrowserViewModel
  
  @State private var progress: Double = 0.0
  @State private var zoomScale: CGFloat = 1.0
  
  @State var shareText: ShareText?
  
  init(urlString: String) {
    _viewModel = StateObject(wrappedValue: BrowserViewModel(urlString: urlString))
  }
  
  var body: some View {
    VStack(spacing: 0) {
      topBar
      
      if let url =  URL(string: viewModel.urlString) {
        WebView(zoomScale: $zoomScale, url: url, viewModel: viewModel, progress: $progress)
        .edgesIgnoringSafeArea(.all)
      } else {
        Text("Please, enter a url.")
      }
      
//      bottomBar
    }
    .sheet(item: $shareText) { shareText in
      ActivityView(text: shareText.text)
        .presentationDetents([.fraction(0.5)])
        .presentationDragIndicator(.visible)
    }
  }
  
  private var topBar: some View {
    VStack(spacing: 0) {
      ZStack {
        HStack {
            Button(action: {
              viewModel.goBack()
            }) {
              Image(systemName: "arrow.left")
                    .foregroundStyle(.black)
            }
            .disabled(!(viewModel.webView?.canGoBack ?? false))
            .opacity(!(viewModel.webView?.canGoBack ?? false) ? 0.5 : 1)
            Spacer()
          Button {
            dismiss()
          } label: {
            Image(systemName: "xmark")
              .font(.system(size: 17, weight: .semibold))
              .foregroundStyle(.black)
          }
          
      
                    
        }
      }
      .padding(.horizontal)
      .padding(.bottom, 16)
      .background(.white)
      
      ProgressView(value: progress)
        .progressViewStyle(LinearProgressViewStyle())
        .tint(.red)
        .frame(height: 2)
        .opacity(progress < 1.0 ? 1 : 0)
        .animation(.easeInOut(duration: 0.3), value: progress)
    }
  }

  private var bottomBar: some View {
    HStack {
     
      
      Spacer()
      
      Button(action: {
        viewModel.goForward()
        print("forward")
      }) {
        Image(systemName: "chevron.forward")
      }
      .disabled(!(viewModel.webView?.canGoForward ?? false))
      .opacity(!(viewModel.webView?.canGoForward ?? false) ? 0.5 : 1)
      
      Spacer()
      
      Button {
        shareText = ShareText(text: viewModel.urlString)
      } label: {
        Image(systemName: "square.and.arrow.up")
      }

      Spacer()
      
      Button {
        openURL(URL(string: viewModel.urlString)!)
      } label: {
        Image(systemName: "safari")
      }
    }
    .padding()
    .padding(.horizontal)
    .frame(maxWidth: .infinity)
    .background(.black)
    .foregroundStyle(.blue)
  }


}

struct ActivityView: UIViewControllerRepresentable {
  let text: String
  
  func makeUIViewController(context: UIViewControllerRepresentableContext<ActivityView>) -> UIActivityViewController {
    return UIActivityViewController(activityItems: [text], applicationActivities: nil)
  }
  
  func updateUIViewController(_ uiViewController: UIActivityViewController, context: UIViewControllerRepresentableContext<ActivityView>) {}
}

struct ShareText: Identifiable {
  let id = UUID()
  let text: String
}