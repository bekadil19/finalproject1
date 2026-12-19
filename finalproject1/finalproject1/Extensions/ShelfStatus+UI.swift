import UIKit

extension ShelfStatus {
    var badgeTextColor: UIColor {
        switch self {
        case .wantToRead: return .systemOrange
        case .reading: return .systemIndigo
        case .read: return .systemGreen
        }
    }

    var badgeBackgroundColor: UIColor {
        badgeTextColor.withAlphaComponent(0.15)
    }
}

extension ShelfStatus {
    static func fromFilterSegment(_ index: Int) -> ShelfStatus? {
        guard index > 0, index <= allCases.count else { return nil }
        return allCases[index - 1]
    }
}
