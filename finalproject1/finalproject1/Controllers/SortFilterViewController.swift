import UIKit

final class SortFilterViewController: UIViewController {
    @IBOutlet private weak var sortSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var availableSwitch: UISwitch!
    @IBOutlet private weak var yearTextField: UITextField!

    var filter = SearchFilter.default

    var onApply: ((SearchFilter) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        yearTextField.delegate = self
        show(filter)
    }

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

extension SortFilterViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        let current = textField.text ?? ""
        guard let textRange = Range(range, in: current) else { return false }
        let updated = current.replacingCharacters(in: textRange, with: string)
        return updated.count <= 4 && updated.allSatisfy(\.isNumber)
    }
}
