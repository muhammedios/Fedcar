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

    private let defaultURL = URL(string: "https://fedcar.com.tr")!
    private let lastURLKey = "lastVisitedURL"

    init() {
        let configuration = WKWebViewConfiguration()
        self.webView = WKWebView(frame: .zero, configuration: configuration)
        self.webView.allowsBackForwardNavigationGestures = true

        let startURL: URL
        if let saved = UserDefaults.standard.string(forKey: lastURLKey),
           let savedURL = URL(string: saved) {
            startURL = savedURL
        } else {
            startURL = defaultURL
        }

        self.webView.load(URLRequest(url: startURL))
    }

    func refreshNavigationState() {
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        isLoading = webView.isLoading
    }

    func reload() {
        hasError = false
        if webView.url != nil {
            webView.reload()
        } else {
            webView.load(URLRequest(url: defaultURL))
        }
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
            viewModel.refreshNavigationState()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            viewModel.refreshNavigationState()
            viewModel.saveCurrentURL()
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            viewModel.refreshNavigationState()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            viewModel.hasError = true
            viewModel.refreshNavigationState()
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            viewModel.hasError = true
            viewModel.refreshNavigationState()
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }
    }
}
