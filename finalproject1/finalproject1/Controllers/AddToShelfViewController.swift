import UIKit
import Kingfisher

protocol AddToShelfViewControllerDelegate: AnyObject {
    func addToShelfViewController(_ controller: AddToShelfViewController, didSave entry: ShelfEntry)
    func addToShelfViewController(_ controller: AddToShelfViewController, didRemove book: Book)
}

final class AddToShelfViewController: UIViewController {
    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var statusSegmentedControl: UISegmentedControl!
    @IBOutlet private var starButtons: [UIButton]!
    @IBOutlet private weak var favoriteSwitch: UISwitch!
    @IBOutlet private weak var noteTextView: UITextView!
    @IBOutlet private weak var removeButton: UIButton!

    var book: Book?
    var existingEntry: ShelfEntry?
    weak var delegate: AddToShelfViewControllerDelegate?

    private var rating = 0 {
        didSet { updateStars() }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        fillForm()
    }

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func saveTapped(_ sender: UIBarButtonItem) {
        guard let book else { return }
        let statusIndex = statusSegmentedControl.selectedSegmentIndex
        let status = ShelfStatus.allCases.indices.contains(statusIndex) ? ShelfStatus.allCases[statusIndex] : .wantToRead
        let entry = ShelfEntry(
            book: book,
            status: status,
            rating: rating,
            isFavorite: favoriteSwitch.isOn,
            note: noteTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        delegate?.addToShelfViewController(self, didSave: entry)
        dismiss(animated: true)
    }

    @IBAction private func removeTapped(_ sender: UIButton) {
        guard let book else { return }
        delegate?.addToShelfViewController(self, didRemove: book)
        dismiss(animated: true)
    }

    @IBAction private func starTapped(_ sender: UIButton) {
        rating = (rating == sender.tag) ? 0 : sender.tag
    }

    private func setupAppearance() {
        coverImageView.layer.cornerRadius = 6
        coverImageView.clipsToBounds = true
        coverImageView.backgroundColor = .secondarySystemBackground
        coverImageView.tintColor = .systemGray
        noteTextView.layer.cornerRadius = 10
        noteTextView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
    }

    private func fillForm() {
        guard let book else { return }
        titleLabel.text = book.title
        authorLabel.text = book.authorText
        coverImageView.kf.setImage(with: book.coverURL(size: .small), placeholder: UIImage(systemName: "book.closed"))

        if let entry = existingEntry {
            title = "Edit Shelf"
            statusSegmentedControl.selectedSegmentIndex = ShelfStatus.allCases.firstIndex(of: entry.status) ?? 0
            rating = entry.rating
            favoriteSwitch.isOn = entry.isFavorite
            noteTextView.text = entry.note
            removeButton.isHidden = false
        } else {
            title = "Add to Shelf"
            rating = 0
            removeButton.isHidden = true
        }
    }

    private func updateStars() {
        for button in starButtons {
            let isFilled = button.tag <= rating
            button.setImage(UIImage(systemName: isFilled ? "star.fill" : "star"), for: .normal)
        }
    }
}
