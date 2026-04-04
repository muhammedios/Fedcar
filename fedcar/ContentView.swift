import SwiftUI
import WebKit

struct ContentView: View {
    @StateObject private var webViewModel = WebViewModel()
    @EnvironmentObject var favoritesStore: FavoritesStore
    @State private var showFavorites = false

    var body: some View {
        NavigationStack {
            ZStack {
                WebView(viewModel: webViewModel)
                    .ignoresSafeArea()

                if webViewModel.isLoading && !webViewModel.hasError {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }

                if webViewModel.hasError {
                    ErrorView { webViewModel.reload() }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showFavorites = true
                    } label: {
                        Image(systemName: "heart.text.square")
                    }
                }

                ToolbarItemGroup(placement: .bottomBar) {
                    // Geri
                    Button {
                        webViewModel.webView.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!webViewModel.canGoBack)

                    Spacer()

                    // İleri
                    Button {
                        webViewModel.webView.goForward()
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!webViewModel.canGoForward)

                    Spacer()

                    // Favori ekle / çıkar
                    favoriteButton

                    Spacer()

                    // Paylaş
                    shareButton

                    Spacer()

                    // Ana Sayfa
                    Button {
                        webViewModel.goHome()
                    } label: {
                        Image(systemName: "house")
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .openFavorites)) { _ in
                showFavorites = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .openSearch)) { _ in
                webViewModel.goHome()
            }
            .sheet(isPresented: $showFavorites) {
                FavoritesView { url in
                    webViewModel.navigate(to: url)
                    showFavorites = false
                }
            }
        }
    }

    // MARK: - Favori Butonu

    @ViewBuilder
    private var favoriteButton: some View {
        let isFav = favoritesStore.isFavorite(urlString: webViewModel.currentURLString)
        Button {
            guard !webViewModel.currentURLString.isEmpty else { return }
            favoritesStore.toggle(
                title: webViewModel.pageTitle,
                urlString: webViewModel.currentURLString
            )
        } label: {
            Image(systemName: isFav ? "heart.fill" : "heart")
                .foregroundStyle(isFav ? Color.red : Color.primary)
        }
        .disabled(webViewModel.currentURLString.isEmpty)
    }

    // MARK: - Paylaş Butonu

    @ViewBuilder
    private var shareButton: some View {
        if let url = URL(string: webViewModel.currentURLString), !webViewModel.currentURLString.isEmpty {
            ShareLink(item: url) {
                Image(systemName: "square.and.arrow.up")
            }
        } else {
            Image(systemName: "square.and.arrow.up")
                .foregroundStyle(Color.secondary)
        }
    }
}

// MARK: - Hata Ekranı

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
        .environmentObject(FavoritesStore())
}
