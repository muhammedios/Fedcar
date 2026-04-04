//
//  WebView.swift
//  fedcar
//
//  Created by Muhammed Yılmaz on 28.01.2026.
//

import Combine
import SwiftUI
import WebKit

final class WebViewModel: ObservableObject {
    let webView: WKWebView
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var isLoading = false
    @Published var hasError = false
    @Published var pageTitle = ""
    @Published var currentURLString = ""

    private let defaultURL = URL(string: "https://fedcar.com.tr")!
    private let lastURLKey = "lastVisitedURL"

    init() {
        let configuration = WKWebViewConfiguration()
        self.webView = WKWebView(frame: .zero, configuration: configuration)
        self.webView.allowsBackForwardNavigationGestures = true

        // KVO ile title, url, canGoBack/Forward, isLoading anlık takip edilir.
        // delegate callback'lerinde title henüz set olmamış olabileceği için
        // Combine publisher kullanmak çok daha güvenilir.
        webView.publisher(for: \.title).map { $0 ?? "" }.assign(to: &$pageTitle)
        webView.publisher(for: \.url).map { $0?.absoluteString ?? "" }.assign(to: &$currentURLString)
        webView.publisher(for: \.canGoBack).assign(to: &$canGoBack)
        webView.publisher(for: \.canGoForward).assign(to: &$canGoForward)
        webView.publisher(for: \.isLoading).assign(to: &$isLoading)

        let startURL: URL
        if let saved = UserDefaults.standard.string(forKey: lastURLKey),
           let savedURL = URL(string: saved) {
            startURL = savedURL
        } else {
            startURL = defaultURL
        }

        webView.load(URLRequest(url: startURL))
    }

    func reload() {
        hasError = false
        if webView.url != nil {
            webView.reload()
        } else {
            webView.load(URLRequest(url: defaultURL))
        }
    }

    func navigate(to url: URL) {
        hasError = false
        webView.load(URLRequest(url: url))
    }

    func goHome() {
        navigate(to: defaultURL)
    }

    func saveCurrentURL() {
        if let url = webView.url {
            UserDefaults.standard.set(url.absoluteString, forKey: lastURLKey)
        }
    }
}

struct WebView: UIViewRepresentable {
    @ObservedObject var viewModel: WebViewModel

    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }

    func makeUIView(context: Context) -> WKWebView {
        viewModel.webView.navigationDelegate = context.coordinator
        viewModel.webView.uiDelegate = context.coordinator

        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(Coordinator.handleRefresh(_:)), for: .valueChanged)
        viewModel.webView.scrollView.refreshControl = refresh

        return viewModel.webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

extension WebView {
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let viewModel: WebViewModel

        init(viewModel: WebViewModel) {
            self.viewModel = viewModel
        }

        @objc func handleRefresh(_ sender: UIRefreshControl) {
            viewModel.reload()
            sender.endRefreshing()
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            viewModel.hasError = false
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            viewModel.saveCurrentURL()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            viewModel.hasError = true
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            viewModel.hasError = true
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }
    }
}
