import Foundation

// MARK: - Sort order

enum SortOrder: Int, CaseIterable {
    case relevance      // the order Open Library returned
    case title          // A → Z
    case newest         // newest first publish year first
}

// MARK: - Search filter

/// Settings chosen on the Sort & Filter screen. A struct: just values, copied when passed around.
struct SearchFilter: Equatable {
    var sortOrder: SortOrder = .relevance
    var onlyAvailableToRead = false
    var publishedAfter: Int?

    static let `default` = SearchFilter()

    /// True when anything differs from the default (used to highlight the Sort button).
    var isActive: Bool {
        self != .default
    }

    /// Filters and sorts the loaded search results.
    func apply(to books: [Book]) -> [Book] {
        var result = books
        if onlyAvailableToRead {
            result = result.filter { $0.isFreeToRead }
        }
        if let year = publishedAfter {
            result = result.filter { ($0.firstPublishYear ?? 0) > year }
        }
        switch sortOrder {
        case .relevance:
            break
        case .title:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .newest:
            result.sort { ($0.firstPublishYear ?? 0) > ($1.firstPublishYear ?? 0) }
        }
        return result
    }
}
