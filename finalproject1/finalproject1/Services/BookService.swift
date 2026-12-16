import Foundation

/// All networking lives here, so view controllers never touch URLSession.
/// A class because it is one shared object that keeps its session and decoder.
final class BookService {

    // MARK: - Properties

    static let shared = BookService()

    private let session: URLSession
    private let decoder = JSONDecoder()
    private let baseURL = "https://openlibrary.org"
    private let gutendexURL = "https://gutendex.com/books"
    private let searchFields = "key,title,author_name,author_key,first_publish_year,cover_i,ebook_access,ia,number_of_pages_median,id_project_gutenberg"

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

    // MARK: - Free books (Project Gutenberg)

    /// Looks for a free edition of the book on Project Gutenberg.
    /// Returns the link to its plain text, or nil if there is no free edition.
    func findFreeEdition(of book: Book, completion: @escaping (Result<URL?, NetworkError>) -> Void) {
        let authorLastName = book.authorNames?.first?.split(separator: " ").last.map(String.init) ?? ""
        var components = URLComponents(string: gutendexURL)
        components?.queryItems = [URLQueryItem(name: "search", value: "\(book.title) \(authorLastName)")]
        guard let url = components?.url else {
            completion(.failure(.badURL))
            return
        }
        fetch(GutendexResponse.self, from: url) { result in
            completion(result.map { response in
                response.results.first { $0.matches(book) }?.plainTextURL
            })
        }
    }

    /// Downloads the whole text of a book and removes the Gutenberg license header and footer.
    func fetchBookText(from url: URL, completion: @escaping (Result<String, NetworkError>) -> Void) {
        fetchData(from: url) { result in
            completion(result.flatMap { data in
                guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) else {
                    return .failure(.decoding)
                }
                return .success(GutenbergText.clean(text))
            })
        }
    }

    // MARK: - Private helpers

    /// Downloads raw data, checks the answer, and calls completion on the main thread
    /// so the UI can be updated safely.
    private func fetchData(from url: URL, completion: @escaping (Result<Data, NetworkError>) -> Void) {
        session.dataTask(with: url) { data, response, error in
            let result: Result<Data, NetworkError>

            if error != nil {
                result = .failure(.noConnection)
            } else if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                result = .failure(.badResponse(statusCode: http.statusCode))
            } else if let data {
                result = .success(data)
            } else {
                result = .failure(.decoding)
            }

            DispatchQueue.main.async {
                completion(result)
            }
        }.resume()
    }

    /// One generic function for every JSON request: download with fetchData, then decode.
    private func fetch<T: Decodable>(_ type: T.Type,
                                     from url: URL,
                                     completion: @escaping (Result<T, NetworkError>) -> Void) {
        fetchData(from: url) { [decoder] result in
            completion(result.flatMap { data in
                guard let decoded = try? decoder.decode(T.self, from: data) else {
                    return .failure(.decoding)
                }
                return .success(decoded)
            })
        }
    }
}
