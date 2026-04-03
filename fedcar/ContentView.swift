//
//  ContentView.swift
//  fedcar
//
//  Created by Muhammed Yılmaz on 28.01.2026.
//

import SwiftUI
import WebKit

struct ContentView: View {
    @StateObject private var webViewModel = WebViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                WebView(viewModel: webViewModel)
                    .ignoresSafeArea()

                if webViewModel.isLoading && !webViewModel.hasError {
                    VStack {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .scaleEffect(1.5)
                            .padding(20)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                }

                if webViewModel.hasError {
                    ErrorView {
                        webViewModel.reload()
                    }
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        webViewModel.webView.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!webViewModel.canGoBack)

                    Spacer()

                    Button {
                        webViewModel.webView.goForward()
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!webViewModel.canGoForward)

                    Spacer()

                    Button {
                        webViewModel.reload()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
}

struct ErrorView: View {
    let onRetry: () -> Void

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "wifi.slash")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)

                Text("Bağlantı Kurulamadı")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("İnternet bağlantınızı kontrol edip tekrar deneyin.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)

                Button(action: onRetry) {
                    Text("Tekrar Dene")
                        .fontWeight(.medium)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
