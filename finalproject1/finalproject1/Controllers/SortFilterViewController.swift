import UIKit

/// Modal screen: sort order, "only available to read" and "published after".
/// Sends the chosen filter back with a closure (the search screen uses a delegate elsewhere,
/// so the project shows both ways of passing data back).
final class SortFilterViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var sortSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var availableSwitch: UISwitch!
    @IBOutlet private weak var yearTextField: UITextField!

    // MARK: - Properties

    /// Passed forward: the filter that is active right now.
    var filter = SearchFilter.default

    /// Called with the new filter when the user taps Apply.
    var onApply: ((SearchFilter) -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        yearTextField.delegate = self
        show(filter)
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIBarButtonItem) {
        onApply?(readFilter())
        dismiss(animated: true)
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        show(.default)
    }

    // MARK: - Private helpers

    private func show(_ filter: SearchFilter) {
        sortSegmentedControl.selectedSegmentIndex = filter.sortOrder.rawValue
        availableSwitch.isOn = filter.onlyAvailableToRead
        yearTextField.text = filter.publishedAfter.map { String($0) }
    }

    private func readFilter() -> SearchFilter {
        let sortOrder = SortOrder(rawValue: sortSegmentedControl.selectedSegmentIndex) ?? .relevance
        let yearText = yearTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        return SearchFilter(
            sortOrder: sortOrder,
            onlyAvailableToRead: availableSwitch.isOn,
            publishedAfter: Int(yearText)
        )
    }
}

// MARK: - UITextFieldDelegate

extension SortFilterViewController: UITextFieldDelegate {

    /// Allow only digits, at most 4 of them (a year).
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        let current = textField.text ?? ""
        guard let textRange = Range(range, in: current) else { return false }
        let updated = current.replacingCharacters(in: textRange, with: string)
        return updated.count <= 4 && updated.allSatisfy(\.isNumber)
    }
}
