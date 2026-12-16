import UIKit

/// Main screen: search books, filter them by shelf status, show loading / error / empty states.
final class SearchViewController: UIViewController {

    // MARK: - Types

    private enum ViewState {
        case loading
        case loaded
        case empty
        case error(String)

        /// True when the screen shows search results (a list or "nothing found").
        var showsResults: Bool {
            switch self {
            case .loaded, .empty: return true
            case .loading, .error: return false
            }
        }
    }

    // MARK: - Outlets

    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var loadingView: UIStackView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorView: UIStackView!
    @IBOutlet private weak var errorMessageLabel: UILabel!
    @IBOutlet private weak var emptyView: UIStackView!

    // MARK: - Properties

    private let bookService = BookService.shared
    private let shelfStorage = ShelfStorage.shared
    private let defaultQuery = "classic novels"
    private let detailsSegueIdentifier = "showDetails"

    private var books: [Book] = []
    private var lastQuery = ""

    /// Search-as-you-type: wait until the user stops typing before calling the API.
    private let searchDelay: TimeInterval = 0.5
    private let minimumQueryLength = 3
    private var pendingSearch: DispatchWorkItem?

    private var state: ViewState = .loading {
        didSet { render() }
    }

    /// Segment 0 is "All", segments 1...3 are the ShelfStatus cases in order.
    private var selectedStatus: ShelfStatus? {
        let index = filterSegmentedControl.selectedSegmentIndex
        guard index > 0, index <= ShelfStatus.allCases.count else { return nil }
        return ShelfStatus.allCases[index - 1]
    }

    /// Books after applying the shelf filter.
    private var visibleBooks: [Book] {
        guard let status = selectedStatus else { return books }
        return books.filter { shelfStorage.entry(for: $0)?.status == status }
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        searchBar.delegate = self
        search(query: defaultQuery)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: true)
        }
        // Shelf badges may have changed on another screen.
        if state.showsResults {
            showResults()
        }
    }

    // MARK: - Navigation

    /// Passes the tapped book forward to the details screen.
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == detailsSegueIdentifier,
              let details = segue.destination as? BookDetailsViewController,
              let book = sender as? Book else { return }
        details.book = book
    }

    // MARK: - Actions

    @IBAction private func filterChanged(_ sender: UISegmentedControl) {
        if state.showsResults {
            showResults()
        }
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        search(query: lastQuery.isEmpty ? defaultQuery : lastQuery)
    }

    // MARK: - Networking

    private func search(query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        lastQuery = trimmed
        state = .loading

        bookService.searchBooks(query: trimmed) { [weak self] result in
            guard let self, trimmed == self.lastQuery else { return }
            switch result {
            case .success(let books):
                self.books = books
                self.showResults()
            case .failure(let error):
                self.books = []
                self.state = .error(error.message)
            }
        }
    }

    // MARK: - UI updates

    private func showResults() {
        state = visibleBooks.isEmpty ? .empty : .loaded
    }

    private func render() {
        var isLoading = false
        var isError = false
        var isEmpty = false

        switch state {
        case .loading:
            isLoading = true
        case .loaded:
            tableView.reloadData()
        case .empty:
            isEmpty = true
        case .error(let message):
            errorMessageLabel.text = message
            isError = true
        }

        loadingView.isHidden = !isLoading
        errorView.isHidden = !isError
        emptyView.isHidden = !isEmpty
        tableView.isHidden = isLoading || isError || isEmpty
        if isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
}

// MARK: - UITableViewDataSource

extension SearchViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleBooks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: BookCell.reuseIdentifier,
            for: indexPath
        ) as? BookCell else {
            return UITableViewCell()
        }
        let book = visibleBooks[indexPath.row]
        cell.configure(with: book, shelfStatus: shelfStorage.entry(for: book)?.status)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension SearchViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let book = visibleBooks[indexPath.row]
        performSegue(withIdentifier: detailsSegueIdentifier, sender: book)
    }
}

// MARK: - UISearchBarDelegate

extension SearchViewController: UISearchBarDelegate {

    /// Called on every typed or deleted character.
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        pendingSearch?.cancel()

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty {
            // The field was cleared (for example with the ⓧ button): show the default list again.
            search(query: defaultQuery)
            return
        }
        guard query.count >= minimumQueryLength else { return }

        let workItem = DispatchWorkItem { [weak self] in
            self?.search(query: query)
        }
        pendingSearch = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + searchDelay, execute: workItem)
    }

    /// Return key: search right away, without waiting.
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        pendingSearch?.cancel()
        searchBar.resignFirstResponder()
        search(query: searchBar.text ?? "")
    }
}
