import UIKit

final class MyShelfViewController: UIViewController {
    @IBOutlet private weak var filterSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyView: UIStackView!

    private let shelfStorage = ShelfStorage.shared
    private let detailsSegueIdentifier = "showDetails"
    private var entries: [ShelfEntry] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadShelf()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == detailsSegueIdentifier,
              let details = segue.destination as? BookDetailsViewController,
              let book = sender as? Book else { return }
        details.book = book
    }

    @IBAction private func filterChanged(_ sender: UISegmentedControl) {
        reloadShelf()
    }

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

extension MyShelfViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: detailsSegueIdentifier, sender: entries[indexPath.row].book)
    }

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
