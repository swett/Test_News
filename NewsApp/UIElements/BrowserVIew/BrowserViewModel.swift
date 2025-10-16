//
//  BrowserViewModel.swift
//  NewsApp
//
//  Created by Mykyta Kurochka on 16.10.2025.
//


import SwiftUI
import Foundation
import WebKit

class BrowserViewModel: NSObject, ObservableObject, WKNavigationDelegate {
  weak var webView: WKWebView? {
    didSet {
      webView?.navigationDelegate = self
    }
  }
  
  @Published var urlString: String
  
  init(urlString: String) {
    self.urlString = urlString
  }
  
  func loadURLString() {
    if let url = URL(string: urlString) {
      webView?.load(URLRequest(url: url))
    }
  }
  
  func goBack() {
    webView?.goBack()
  }
  
  func goForward() {
    webView?.goForward()
  }
  
  func reload() {
    webView?.reload()
  }
}
