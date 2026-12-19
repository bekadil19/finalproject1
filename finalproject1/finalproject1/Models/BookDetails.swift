import Foundation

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

struct TextValue: Decodable {
    let value: String
}

struct RatingsResponse: Decodable {
    let summary: Summary

    struct Summary: Decodable {
        let average: Double?
        let count: Int?
    }
}
