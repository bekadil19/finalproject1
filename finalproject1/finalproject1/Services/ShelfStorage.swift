import Foundation

final class ShelfStorage {
    static let shared = ShelfStorage()

    private let defaults: UserDefaults
    private let storageKey = "shelf_entries"

    private var entries: [String: ShelfEntry] = [:]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    var allEntries: [ShelfEntry] {
        entries.values.sorted { $0.book.title < $1.book.title }
    }

    func entry(for book: Book) -> ShelfEntry? {
        entries[book.key]
    }

    func save(_ entry: ShelfEntry) {
        entries[entry.book.key] = entry
        persist()
    }

    func remove(_ book: Book) {
        entries[book.key] = nil
        persist()
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([String: ShelfEntry].self, from: data) else {
            return
        }
        entries = decoded
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
