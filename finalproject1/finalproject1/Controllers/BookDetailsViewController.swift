import UIKit
import Kingfisher

/// Details of one book: cover, facts, subjects, description, Read and Add to Shelf buttons.
final class BookDetailsViewController: UIViewController {

    // MARK: - Types

    private enum DetailsState {
        case loading
        case loaded(BookDetails)
        case error(String)
    }

    // MARK: - Outlets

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

    // MARK: - Properties

    /// Passed forward from the search screen in prepare(for:sender:).
    var book: Book?

    private let bookService = BookService.shared
    /// Link to the free text on Project Gutenberg, if this book has one.
    private var freeTextURL: URL?
    private let readerSegueIdentifier = "showReader"
    private let maxSubjects = 5

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        guard let book else { return }
        showBasicInfo(of: book)
        loadDetails()
        loadRating()
        findFreeEdition()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == readerSegueIdentifier,
              let reader = segue.destination as? ReaderViewController else { return }
        reader.textURL = freeTextURL
        reader.bookTitle = book?.title
    }

    // MARK: - Actions

    @IBAction private func readTapped(_ sender: UIButton) {
        performSegue(withIdentifier: readerSegueIdentifier, sender: nil)
    }

    @IBAction private func addToShelfTapped(_ sender: UIButton) {
        // Stage 5: present the Add to Shelf screen here.
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadDetails()
    }

    // MARK: - Setup

    private func setupAppearance() {
        coverImageView.layer.cornerRadius = 10
        coverImageView.clipsToBounds = true
        coverImageView.backgroundColor = .secondarySystemBackground
        coverImageView.tintColor = .systemGray
        freeBadgeView.layer.cornerRadius = 6
        factViews.forEach { $0.layer.cornerRadius = 12 }
    }

    /// Everything we already know from the search result is shown at once.
    private func showBasicInfo(of book: Book) {
        titleLabel.text = book.title
        authorLabel.text = book.authorText
        yearValueLabel.text = book.yearText
        pagesValueLabel.text = book.pagesText
        ratingValueLabel.text = "—"
        // Shown only after a free edition is found on Project Gutenberg.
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

    // MARK: - Networking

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

    /// The rating is optional: if it fails, the "—" placeholder simply stays.
    private func loadRating() {
        guard let book else { return }
        bookService.fetchRating(workID: book.workID) { [weak self] result in
            if case .success(let average?) = result {
                self?.ratingValueLabel.text = String(format: "★ %.1f", average)
            }
        }
    }

    /// The Read button appears only if Project Gutenberg has this book.
    /// Usually Open Library already gives us the Gutenberg number; if not, we ask Gutendex.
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

    // MARK: - UI updates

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

    /// Open Library descriptions often end with a "----------" block of links. Keep only the text before it.
    private func cleanedDescription(_ text: String?) -> String? {
        guard let text else { return nil }
        let mainPart = text.components(separatedBy: "----------").first ?? text
        let trimmed = mainPart.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
