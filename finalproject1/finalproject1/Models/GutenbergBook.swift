import Foundation

struct GutendexResponse: Decodable {
    let results: [GutenbergBook]
}

struct GutenbergBook: Decodable {
    let id: Int
    let title: String
    let authors: [Person]
    let formats: [String: String]

    struct Person: Decodable {
        let name: String
    }
}

extension GutenbergBook {
    var plainTextURL: URL? {
        let preferred = formats["text/plain; charset=utf-8"]
        let anyPlainText = formats.first { $0.key.hasPrefix("text/plain") && !$0.value.hasSuffix(".zip") }?.value
        guard let link = preferred ?? anyPlainText else { return nil }
        return URL(string: link)
    }

    func matches(_ book: Book) -> Bool {
        let sameTitle = title.lowercased().hasPrefix(book.title.lowercased())
        guard let authorLastName = book.authorNames?.first?.split(separator: " ").last?.lowercased() else {
            return sameTitle
        }
        let sameAuthor = authors.contains { $0.name.lowercased().contains(authorLastName) }
        return sameTitle && sameAuthor
    }
}

enum GutenbergText {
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
