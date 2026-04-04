import Foundation
import Combine

final class FavoritesStore: ObservableObject {
    @Published private(set) var items: [FavoriteItem] = []

    private let storeKey = "savedFavorites"

    init() { load() }

    func toggle(title: String, urlString: String) {
        if let idx = items.firstIndex(where: { $0.urlString == urlString }) {
            items.remove(at: idx)
        } else {
            items.insert(FavoriteItem(title: title, urlString: urlString), at: 0)
        }
        save()
    }

    func isFavorite(urlString: String) -> Bool {
        items.contains { $0.urlString == urlString }
    }

    func remove(at offsets: IndexSet) {
        offsets.sorted().reversed().forEach { items.remove(at: $0) }
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: storeKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storeKey),
              let saved = try? JSONDecoder().decode([FavoriteItem].self, from: data)
        else { return }
        items = saved
    }
}
