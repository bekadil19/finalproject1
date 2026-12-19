import Foundation

enum SortOrder: Int, CaseIterable {
    case relevance
    case title
    case newest
}

struct SearchFilter: Equatable {
    var sortOrder: SortOrder = .relevance
    var onlyAvailableToRead = false
    var publishedAfter: Int?

    static let `default` = SearchFilter()

    var isActive: Bool {
        self != .default
    }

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
