import Foundation

struct FavoriteItem: Codable, Identifiable, Equatable {
    let id: UUID
    var title: String
    var urlString: String
    var savedDate: Date

    init(title: String, urlString: String) {
        self.id = UUID()
        self.title = title.isEmpty ? urlString : title
        self.urlString = urlString
        self.savedDate = Date()
    }

    var url: URL? { URL(string: urlString) }
}
