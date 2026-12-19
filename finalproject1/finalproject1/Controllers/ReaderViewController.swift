import UIKit

final class ReaderViewController: UIViewController {
    @IBOutlet private weak var textView: UITextView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorView: UIStackView!
    @IBOutlet private weak var errorMessageLabel: UILabel!

    var textURL: URL?
    var bookTitle: String?

    private let bookService = BookService.shared
    private let fontSizeRange: ClosedRange<CGFloat> = 14...30
    private let fontSizeStep: CGFloat = 2
    private var fontSize: CGFloat = 18

    override func viewDidLoad() {
        super.viewDidLoad()
        title = bookTitle
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)
        applyFontSize()
        loadBook()
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        loadBook()
    }

    @IBAction private func increaseFontTapped(_ sender: UIBarButtonItem) {
        changeFontSize(by: fontSizeStep)
    }

    @IBAction private func decreaseFontTapped(_ sender: UIBarButtonItem) {
        changeFontSize(by: -fontSizeStep)
    }

    private func loadBook() {
        guard let textURL else {
            showError("This book can't be opened.")
            return
        }
        errorView.isHidden = true
        textView.isHidden = true
        activityIndicator.startAnimating()

        bookService.fetchBookText(from: textURL) { [weak self] result in
            guard let self else { return }
            self.activityIndicator.stopAnimating()
            switch result {
            case .success(let text):
                self.textView.text = text
                self.applyFontSize()
                self.textView.isHidden = false
                self.textView.setContentOffset(.zero, animated: false)
            case .failure(let error):
                self.showError(error.message)
            }
        }
    }

    private func showError(_ message: String) {
        activityIndicator.stopAnimating()
        textView.isHidden = true
        errorMessageLabel.text = message
        errorView.isHidden = false
    }

    private func changeFontSize(by delta: CGFloat) {
        fontSize = min(max(fontSize + delta, fontSizeRange.lowerBound), fontSizeRange.upperBound)
        applyFontSize()
    }

    private func applyFontSize() {
        textView.font = UIFont(name: "Georgia", size: fontSize) ?? .systemFont(ofSize: fontSize)
    }
}
