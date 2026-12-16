import UIKit

/// Colors of the shelf badge. Kept in an extension so the model file
/// (ShelfEntry.swift) does not depend on UIKit.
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

// MARK: - Filter segments

extension ShelfStatus {

    /// For the "All / Want to Read / Reading / Read" segmented controls on Search and My Shelf.
    /// Segment 0 is "All" (no status), segments 1...3 are the cases in order.
    /// One function used by both screens, so the rule is not duplicated.
    static func fromFilterSegment(_ index: Int) -> ShelfStatus? {
        guard index > 0, index <= allCases.count else { return nil }
        return allCases[index - 1]
    }
}
