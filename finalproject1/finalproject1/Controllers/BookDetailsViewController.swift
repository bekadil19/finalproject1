import UIKit
import Kingfisher

final class BookDetailsViewController: UIViewController {
    private enum DetailsState {
        case loading
        case loaded(BookDetails)
        case error(String)
    }

    @IBOutlet private weak var coverImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var freeBadgeView: UIView!
    @IBOutlet private weak var yearValueLabel: UILabel!
    @IBOutlet private weak var pagesValueLabel: UILabel!
    @IBOutlet private weak var ratingValueLabel: UILabel!
    @IBOutlet private var factViews: [UIView]!

    @IBOutlet private weak var loadingView: UIStackView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorView: UIStackView!
    @IBOutlet private weak var errorMessageLabel: UILabel!

    @IBOutlet private weak var subjectsSection: UIStackView!
    @IBOutlet private weak var subjectsLabel: UILabel!
    @IBOutlet private weak var descriptionSection: UIStackView!
    @IBOutlet private weak var descriptionLabel: UILabel!

    @IBOutlet private weak var readButton: UIButton!
    @IBOutlet private weak var addToShelfButton: UIButton!

    var book: Book?

    private let bookService = BookService.shared
    private var freeTextURL: URL?
    private let shelfStorage = ShelfStorage.shared
    private let readerSegueIdentifier = "showReader"
    private let addToShelfSegueIdentifier = "presentAddToShelf"
    private let maxSubjects = 5

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        guard let book else { return }
        showBasicInfo(of: book)
        updateShelfButton()
        loadDetails()
        loadRating()
        findFreeEdition()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier ?? "" {
        case readerSegueIdentifier:
            guard let reader = segue.destination as? ReaderViewController else { return }
            reader.textURL = freeTextURL
            reader.bookTitle = book?.title
        case addToShelfSegueIdentifier:
            guard let navigation = segue.destination as? UINavigationController,
                  let form = navigation.topViewController as? AddToShelfViewController,
                  let book else { return }
            form.book = book
            form.existingEntry = shelfStorage.entry(for: book)
            form.delegate = self
        default:
            break
        }
    }

    @IBAction private func readTapped(_ sender: UIButton) {
        performSegue(withIdentifier: readerSegueIdentifier, sender: nil)
    }

    @IBAction private func addToShelfTapped(_ sender: UIButton) {
        performSegue(withIdentifier: addToShelfSegueIdentifier, sender: nil)
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadDetails()
    }

    private func setupAppearance() {
        coverImageView.layer.cornerRadius = 10
        coverImageView.clipsToBounds = true
        coverImageView.backgroundColor = .secondarySystemBackground
        coverImageView.tintColor = .systemGray
        freeBadgeView.layer.cornerRadius = 6
        factViews.forEach { $0.layer.cornerRadius = 12 }
    }

    private func showBasicInfo(of book: Book) {
        titleLabel.text = book.title
        authorLabel.text = book.authorText
        yearValueLabel.text = book.yearText
        pagesValueLabel.text = book.pagesText
        ratingValueLabel.text = "—"
        freeBadgeView.isHidden = true
        readButton.isHidden = true

        let placeholder = UIImage(systemName: "book.closed")
        coverImageView.contentMode = .center
        coverImageView.kf.setImage(
            with: book.coverURL(size: .large),
            placeholder: placeholder,
            options: [.transition(.fade(0.2))],
            completionHandler: { [weak self] result in
                if case .success(_) = result {
                    self?.coverImageView.contentMode = .scaleAspectFill
                }
            }
        )
    }

    private func loadDetails() {
        guard let book else { return }
        render(.loading)
        bookService.fetchDetails(workID: book.workID) { [weak self] result in
            switch result {
            case .success(let details):
                self?.render(.loaded(details))
            case .failure(let error):
                self?.render(.error(error.message))
            }
        }
    }

    private func loadRating() {
        guard let book else { return }
        bookService.fetchRating(workID: book.workID) { [weak self] result in
            if case .success(let average?) = result {
                self?.ratingValueLabel.text = String(format: "★ %.1f", average)
            }
        }
    }

    private func findFreeEdition() {
        guard let book else { return }
        if let url = book.gutenbergTextURL {
            showReadButton(textURL: url)
            return
        }
        guard book.mightBeFree else { return }
        bookService.findFreeEdition(of: book) { [weak self] result in
            guard case .success(let url?) = result else { return }
            self?.showReadButton(textURL: url)
        }
    }

    private func showReadButton(textURL: URL) {
        freeTextURL = textURL
        freeBadgeView.isHidden = false
        readButton.isHidden = false
    }

    private func updateShelfButton() {
        guard let book else { return }
        if let entry = shelfStorage.entry(for: book) {
            addToShelfButton.configuration?.title = "Edit · \(entry.status.title)"
        } else {
            addToShelfButton.configuration?.title = "Add to Shelf"
        }
    }

    private func render(_ state: DetailsState) {
        loadingView.isHidden = true
        errorView.isHidden = true
        subjectsSection.isHidden = true
        descriptionSection.isHidden = true
        activityIndicator.stopAnimating()

        switch state {
        case .loading:
            loadingView.isHidden = false
            activityIndicator.startAnimating()
        case .loaded(let details):
            showDetails(details)
        case .error(let message):
            errorMessageLabel.text = message
            errorView.isHidden = false
        }
    }

    private func showDetails(_ details: BookDetails) {
        let subjects = details.subjects?.prefix(maxSubjects) ?? []
        subjectsLabel.text = subjects.joined(separator: " · ")
        subjectsSection.isHidden = subjects.isEmpty

        descriptionLabel.text = cleanedDescription(details.description) ?? "No description available."
        descriptionSection.isHidden = false
    }

    private func cleanedDescription(_ text: String?) -> String? {
        guard let text else { return nil }
        let mainPart = text.components(separatedBy: "----------").first ?? text
        let trimmed = mainPart.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

extension BookDetailsViewController: AddToShelfViewControllerDelegate {
    func addToShelfViewController(_ controller: AddToShelfViewController, didSave entry: ShelfEntry) {
        shelfStorage.save(entry)
        updateShelfButton()
    }

    func addToShelfViewController(_ controller: AddToShelfViewController, didRemove book: Book) {
        shelfStorage.remove(book)
        updateShelfButton()
    }
}
