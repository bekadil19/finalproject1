import Foundation

// MARK: - Gutendex response

/// Answer of https://gutendex.com/books?search=... (the Project Gutenberg catalog).
struct GutendexResponse: Decodable {
    let results: [GutenbergBook]
}

// MARK: - Gutenberg book

/// A free (public-domain) edition of a book on Project Gutenberg.
struct GutenbergBook: Decodable {
    let id: Int
    let title: String
    let authors: [Person]
    let formats: [String: String]   // MIME type → download URL

    struct Person: Decodable {
        let name: String            // e.g. "Austen, Jane"
    }
}

extension GutenbergBook {

    /// Link to the plain-text version of the book, UTF-8 if possible.
    var plainTextURL: URL? {
        let preferred = formats["text/plain; charset=utf-8"]
        let anyPlainText = formats.first { $0.key.hasPrefix("text/plain") && !$0.value.hasSuffix(".zip") }?.value
        guard let link = preferred ?? anyPlainText else { return nil }
        return URL(string: link)
    }

    /// Checks that this Gutenberg edition is really the same book, not just a similar title.
    func matches(_ book: Book) -> Bool {
        let sameTitle = title.lowercased().hasPrefix(book.title.lowercased())
        guard let authorLastName = book.authorNames?.first?.split(separator: " ").last?.lowercased() else {
            return sameTitle
        }
        let sameAuthor = authors.contains { $0.name.lowercased().contains(authorLastName) }
        return sameTitle && sameAuthor
    }
}

// MARK: - Book text cleanup

enum GutenbergText {

    /// Gutenberg files start and end with a long license text.
    /// Keep only the book itself, between the "*** START OF" and "*** END OF" lines.
    static func clean(_ text: String) -> String {
        var body = text
        if let start = body.range(of: "*** START OF") {
            let afterStartLine = body[start.upperBound...].firstIndex(of: "\n") ?? start.upperBound
            body = String(body[afterStartLine...])
        }
        if let end = body.range(of: "*** END OF") {
            body = String(body[..<end.lowerBound])
        }
        return body.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
