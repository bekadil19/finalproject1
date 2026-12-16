import UIKit

/// Second tab: books the user saved on the shelf, filtered by status.
final class MyShelfViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyView: UIStackView!

    // MARK: - Properties

    private let shelfStorage = ShelfStorage.shared
    private let detailsSegueIdentifier = "showDetails"
    private var entries: [ShelfEntry] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
    }

    /// The shelf can change on other screens, so it is reloaded every time the tab appears.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadShelf()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == detailsSegueIdentifier,
              let details = segue.destination as? BookDetailsViewController,
              let book = sender as? Book else { return }
        details.book = book
    }

    // MARK: - Actions

    @IBAction private func filterChanged(_ sender: UISegmentedControl) {
        reloadShelf()
    }

    // MARK: - Private helpers

    private func reloadShelf() {
        let status = ShelfStatus.fromFilterSegment(filterSegmentedControl.selectedSegmentIndex)
        entries = shelfStorage.allEntries.filter { entry in
            guard let status else { return true }
            return entry.status == status
        }
        tableView.reloadData()
        emptyView.isHidden = !entries.isEmpty
        tableView.isHidden = entries.isEmpty
    }
}

// MARK: - UITableViewDataSource

extension MyShelfViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        entries.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: BookCell.reuseIdentifier,
            for: indexPath
        ) as? BookCell else {
            return UITableViewCell()
        }
        let entry = entries[indexPath.row]
        cell.configure(with: entry.book, shelfStatus: entry.status)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension MyShelfViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: detailsSegueIdentifier, sender: entries[indexPath.row].book)
    }

    /// Swipe left to remove a book from the shelf.
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let remove = UIContextualAction(style: .destructive, title: "Remove") { [weak self] _, _, completion in
            guard let self else { return }
            self.shelfStorage.remove(self.entries[indexPath.row].book)
            self.reloadShelf()
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [remove])
    }
}
