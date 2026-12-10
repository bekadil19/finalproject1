import Foundation

/// Everything that can go wrong with a request, with a message for the error screen.
enum NetworkError: Error {
    case badURL
    case noConnection
    case badResponse(statusCode: Int)
    case decoding

    var message: String {
        switch self {
        case .badURL:
            return "Something is wrong with the request."
        case .noConnection:
            return "Check your internet connection and try again."
        case .badResponse(let statusCode):
            return "The server answered with error \(statusCode). Try again later."
        case .decoding:
            return "We couldn't read the server's answer."
        }
    }
}
