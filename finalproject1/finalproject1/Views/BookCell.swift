import UIKit
import Kingfisher

/// Custom table view cell: cover, title, author, year and badges.
final class BookCell: UITableViewCell {

    // MARK: - Constants

    static let reuseIdentifier = "BookCell"

    // MARK: - Outlets

    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var yearLabel: UILabel!
    @IBOutlet private weak var statusBadgeView: UIView!
    @IBOutlet private weak var statusBadgeLabel: UILabel!
    @IBOutlet private weak var freeBadgeView: UIView!

    // MARK: - Properties

    private let placeholder = UIImage(
        systemName: "book.closed",
        withConfiguration: UIImage.SymbolConfiguration(pointSize: 22)
    )

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        coverImageView.layer.cornerRadius = 6
        coverImageView.clipsToBounds = true
        coverImageView.backgroundColor = .secondarySystemBackground
        coverImageView.tintColor = .systemGray
        statusBadgeView.layer.cornerRadius = 6
        freeBadgeView.layer.cornerRadius = 6
    }

    /// Cells are reused while scrolling. Without this, a reused cell could
    /// briefly show the cover of another book ("wrong image after scrolling").
    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.kf.cancelDownloadTask()
        coverImageView.image = placeholder
        coverImageView.contentMode = .center
        statusBadgeView.isHidden = true
        freeBadgeView.isHidden = true
    }

    // MARK: - Configuration

    func configure(with book: Book, shelfStatus: ShelfStatus?) {
        titleLabel.text = book.title
        authorLabel.text = book.authorText
        yearLabel.text = book.yearText
        configureCover(url: book.coverURL(size: .medium))
        configureStatusBadge(shelfStatus)
        freeBadgeView.isHidden = !book.isFreeToRead
    }

    // MARK: - Private helpers

    private func configureCover(url: URL?) {
        coverImageView.contentMode = .center
        coverImageView.kf.setImage(
            with: url,
            placeholder: placeholder,
            options: [.transition(.fade(0.2))],
            completionHandler: { [weak self] result in
                if case .success(_) = result {
                    self?.coverImageView.contentMode = .scaleAspectFill
                }
            }
        )
    }

    private func configureStatusBadge(_ status: ShelfStatus?) {
        guard let status else {
            statusBadgeView.isHidden = true
            return
        }
        statusBadgeView.isHidden = false
        statusBadgeLabel.text = status.title
        statusBadgeLabel.textColor = status.badgeTextColor
        statusBadgeView.backgroundColor = status.badgeBackgroundColor
    }
}
