import Foundation

struct SearchResponse: Decodable {
    let numFound: Int
    let docs: [Book]
}

enum CoverSize: String {
    case small = "S"
    case medium = "M"
    case large = "L"
}

struct Book: Codable, Hashable {
    let key: String
    let title: String
    let authorNames: [String]?
    let authorKeys: [String]?
    let firstPublishYear: Int?
    let coverID: Int?
    let ebookAccess: String?
    let archiveIDs: [String]?
    let pages: Int?
    let gutenbergIDs: [String]?

    enum CodingKeys: String, CodingKey {
        case key
        case title
        case authorNames = "author_name"
        case authorKeys = "author_key"
        case firstPublishYear = "first_publish_year"
        case coverID = "cover_i"
        case ebookAccess = "ebook_access"
        case archiveIDs = "ia"
        case pages = "number_of_pages_median"
        case gutenbergIDs = "id_project_gutenberg"
    }
}

extension Book {
    var workID: String {
        key.replacingOccurrences(of: "/works/", with: "")
    }

    var authorText: String {
        authorNames?.first ?? "Unknown author"
    }

    var yearText: String {
        firstPublishYear.map { String($0) } ?? "—"
    }

    var pagesText: String {
        pages.map { String($0) } ?? "—"
    }

    func coverURL(size: CoverSize) -> URL? {
        guard let coverID else { return nil }
        return URL(string: "https://covers.openlibrary.org/b/id/\(coverID)-\(size.rawValue).jpg")
    }

    var gutenbergTextURL: URL? {
        guard let id = gutenbergIDs?.first else { return nil }
        return URL(string: "https://www.gutenberg.org/ebooks/\(id).txt.utf-8")
    }

    var isFreeToRead: Bool {
        gutenbergTextURL != nil
    }

    var mightBeFree: Bool {
        ebookAccess == "public" || (firstPublishYear ?? Int.max) < 1930
    }
}
