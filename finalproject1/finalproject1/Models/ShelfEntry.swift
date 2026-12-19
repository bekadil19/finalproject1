import Foundation

enum ShelfStatus: String, Codable, CaseIterable {
    case wantToRead
    case reading
    case read

    var title: String {
        switch self {
        case .wantToRead: return "Want to Read"
        case .reading: return "Reading"
        case .read: return "Read"
        }
    }
}

struct ShelfEntry: Codable {
    let book: Book
    var status: ShelfStatus
    var rating: Int
    var isFavorite: Bool
    var note: String
}
