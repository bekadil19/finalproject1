import Foundation

// MARK: - Shelf status

/// Where the book is on the user's shelf.
/// Used by the segmented controls on the Search, My Shelf and Add to Shelf screens.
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

// MARK: - Shelf entry

/// A book saved by the user, with everything from the Add to Shelf form.
struct ShelfEntry: Codable {
    let book: Book
    var status: ShelfStatus
    var rating: Int          // 0...5 stars
    var isFavorite: Bool
    var note: String
}
