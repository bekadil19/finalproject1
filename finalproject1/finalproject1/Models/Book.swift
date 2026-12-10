import Foundation

 https://openlibrary.org/search.json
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
    let key: String              // e.g. "/works/OL27448W"
    let title: String
    let authorNames: [String]?
    let authorKeys: [String]?
    let firstPublishYear: Int?
    let coverID: Int?
    let ebookAccess: String?     // "public", "borrowable", "printdisabled", "no_ebook"
    let archiveIDs: [String]?    // Internet Archive identifiers
    let pages: Int?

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

    var readerURL: URL? {
        guard let identifier = archiveIDs?.first else { return nil }
        return URL(string: "https://archive.org/details/\(identifier)")
    }


    var isFreeToRead: Bool {
        ebookAccess == "public" && readerURL != nil
    }
}
