import UIKit
import Kingfisher

final class BookCell: UITableViewCell {
    static let reuseIdentifier = "BookCell"

    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var yearLabel: UILabel!
    @IBOutlet private weak var statusBadgeView: UIView!
    @IBOutlet private weak var statusBadgeLabel: UILabel!
    @IBOutlet private weak var freeBadgeView: UIView!

    private let placeholder = UIImage(
        systemName: "book.closed",
        withConfiguration: UIImage.SymbolConfiguration(pointSize: 22)
    )

    override func awakeFromNib() {
        super.awakeFromNib()
        coverImageView.layer.cornerRadius = 6
        coverImageView.clipsToBounds = true
        coverImageView.backgroundColor = .secondarySystemBackground
        coverImageView.tintColor = .systemGray
        statusBadgeView.layer.cornerRadius = 6
        freeBadgeView.layer.cornerRadius = 6
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.kf.cancelDownloadTask()
        coverImageView.image = placeholder
        coverImageView.contentMode = .center
        statusBadgeView.isHidden = true
        freeBadgeView.isHidden = true
    }

    func configure(with book: Book, shelfStatus: ShelfStatus?) {
        titleLabel.text = book.title
        authorLabel.text = book.authorText
        yearLabel.text = book.yearText
        configureCover(url: book.coverURL(size: .medium))
        configureStatusBadge(shelfStatus)
        freeBadgeView.isHidden = !book.isFreeToRead
    }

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
