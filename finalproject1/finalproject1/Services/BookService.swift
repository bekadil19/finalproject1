import Foundation

/// All networking lives here, so view controllers never touch URLSession.
/// A class because it is one shared object that keeps its session and decoder.
final class BookService {

    // MARK: - Properties

    static let shared = BookService()

    private let session: URLSession
    private let decoder = JSONDecoder()
    private let baseURL = "https://openlibrary.org"
    private let searchFields = "key,title,author_name,author_key,first_publish_year,cover_i,ebook_access,ia,number_of_pages_median"

    // MARK: - Init

    init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Public methods

    /// Search books by title or author.
    func searchBooks(query: String, completion: @escaping (Result<[Book], NetworkError>) -> Void) {
        var components = URLComponents(string: baseURL + "/search.json")
        components?.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "fields", value: searchFields),
            URLQueryItem(name: "limit", value: "30")
        ]
        guard let url = components?.url else {
            completion(.failure(.badURL))
            return
        }
        fetch(SearchResponse.self, from: url) { result in
            completion(result.map { $0.docs })
        }
    }

    /// Description and subjects for the details screen.
    func fetchDetails(workID: String, completion: @escaping (Result<BookDetails, NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/works/\(workID).json") else {
            completion(.failure(.badURL))
            return
        }
        fetch(BookDetails.self, from: url, completion: completion)
    }

    /// Average rating (can be nil if nobody rated the book).
    func fetchRating(workID: String, completion: @escaping (Result<Double?, NetworkError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/works/\(workID)/ratings.json") else {
            completion(.failure(.badURL))
            return
        }
        fetch(RatingsResponse.self, from: url) { result in
            completion(result.map { $0.summary.average })
        }
    }

    // MARK: - Private helpers

    /// One generic function for every request: download, check, decode,
    /// then call completion on the main thread so the UI can update safely.
    private func fetch<T: Decodable>(_ type: T.Type,
                                     from url: URL,
                                     completion: @escaping (Result<T, NetworkError>) -> Void) {
        let decoder = self.decoder
        session.dataTask(with: url) { data, response, error in
            let result: Result<T, NetworkError>

            if error != nil {
                result = .failure(.noConnection)
            } else if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                result = .failure(.badResponse(statusCode: http.statusCode))
            } else if let data, let decoded = try? decoder.decode(T.self, from: data) {
                result = .success(decoded)
            } else {
                result = .failure(.decoding)
            }

            DispatchQueue.main.async {
                completion(result)
            }
        }.resume()
    }
}
