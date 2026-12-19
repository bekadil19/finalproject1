import UIKit

final class SearchViewController: UIViewController {
    private enum ViewState {
        case loading
        case loaded
        case empty
        case error(String)

        var showsResults: Bool {
            switch self {
            case .loaded, .empty: return true
            case .loading, .error: return false
            }
        }
    }

    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var loadingView: UIStackView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var errorView: UIStackView!
    @IBOutlet private weak var errorMessageLabel: UILabel!
    @IBOutlet private weak var emptyView: UIStackView!
    @IBOutlet private weak var sortButton: UIBarButtonItem!

    private let bookService = BookService.shared
    private let shelfStorage = ShelfStorage.shared
    private let defaultQuery = "classic novels"
    private let detailsSegueIdentifier = "showDetails"
    private let sortFilterSegueIdentifier = "presentSortFilter"

    private var books: [Book] = []

    private var filter = SearchFilter.default {
        didSet {
            updateSortButton()
            if state.showsResults {
                showResults()
            }
        }
    }
    private var lastQuery = ""

    private let searchDelay: TimeInterval = 0.5
    private let minimumQueryLength = 3
    private var pendingSearch: DispatchWorkItem?

    private var state: ViewState = .loading {
        didSet { render() }
    }

    private var selectedStatus: ShelfStatus? {
        ShelfStatus.fromFilterSegment(filterSegmentedControl.selectedSegmentIndex)
    }

    private var visibleBooks: [Book] {
        let filtered = filter.apply(to: books)
        guard let status = selectedStatus else { return filtered }
        return filtered.filter { shelfStorage.entry(for: $0)?.status == status }
    }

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
        if state.showsResults {
            showResults()
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier ?? "" {
        case detailsSegueIdentifier:
            guard let details = segue.destination as? BookDetailsViewController,
                  let book = sender as? Book else { return }
            details.book = book
        case sortFilterSegueIdentifier:
            guard let navigation = segue.destination as? UINavigationController,
                  let sortFilter = navigation.topViewController as? SortFilterViewController else { return }
            sortFilter.filter = filter
            sortFilter.onApply = { [weak self] newFilter in
                self?.filter = newFilter
            }
        default:
            break
        }
    }

    @IBAction private func filterChanged(_ sender: UISegmentedControl) {
        if state.showsResults {
            showResults()
        }
    }

    @IBAction private func retryTapped(_ sender: UIButton) {
        search(query: lastQuery.isEmpty ? defaultQuery : lastQuery)
    }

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

    private func updateSortButton() {
        let name = filter.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle"
        sortButton.image = UIImage(systemName: name)
    }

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

extension SearchViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let book = visibleBooks[indexPath.row]
        performSegue(withIdentifier: detailsSegueIdentifier, sender: book)
    }
}

extension SearchViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        pendingSearch?.cancel()

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty {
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

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        pendingSearch?.cancel()
        searchBar.resignFirstResponder()
        search(query: searchBar.text ?? "")
    }
}
