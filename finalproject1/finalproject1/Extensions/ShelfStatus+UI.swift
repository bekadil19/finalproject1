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
