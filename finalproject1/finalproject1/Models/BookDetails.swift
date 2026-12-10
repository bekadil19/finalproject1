import Foundation

// MARK: - Book details

/// Answer of https://openlibrary.org/works/{id}.json
/// "description" is sometimes a plain string and sometimes an object
/// like {"type": "/type/text", "value": "..."}, so we decode it by hand.
struct BookDetails: Decodable {
    let description: String?
    let subjects: [String]?

    enum CodingKeys: String, CodingKey {
        case description
        case subjects
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        subjects = try container.decodeIfPresent([String].self, forKey: .subjects)

        if let text = try? container.decode(String.self, forKey: .description) {
            description = text
        } else if let object = try? container.decode(TextValue.self, forKey: .description) {
            description = object.value
        } else {
            description = nil
        }
    }
}

/// The object form of a text field: {"type": "...", "value": "..."}
struct TextValue: Decodable {
    let value: String
}

// MARK: - Ratings

/// Answer of https://openlibrary.org/works/{id}/ratings.json
struct RatingsResponse: Decodable {
    let summary: Summary

    struct Summary: Decodable {
        let average: Double?
        let count: Int?
    }
}
