import Foundation

/// A short on-device history of what the app did, for debugging automations.
@MainActor
final class ActivityLog: ObservableObject {
    static let shared = ActivityLog()

    struct Entry: Codable, Identifiable {
        var id = UUID()
        var date = Date()
        var title: String
        var detail: String
        var succeeded: Bool
    }

    @Published private(set) var entries: [Entry] = []

    private let key = "hub.activity"
    private let limit = 100

    private init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Entry].self, from: data) {
            entries = saved
        }
    }

    func record(_ title: String, detail: String = "", succeeded: Bool = true) {
        entries.insert(Entry(title: title, detail: detail, succeeded: succeeded), at: 0)
        if entries.count > limit { entries.removeLast(entries.count - limit) }
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func clear() {
        entries = []
        UserDefaults.standard.removeObject(forKey: key)
    }
}
