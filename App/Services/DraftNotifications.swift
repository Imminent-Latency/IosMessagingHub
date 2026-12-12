import Foundation
import HubKit
import UserNotifications

/// Notification plumbing for the "confirm this send" flow.
///
/// A draft notification, whether pushed by the hub through APNs or posted
/// locally by `CheckDraftsIntent`, uses category `DRAFT_CONFIRM` and carries
/// the draft's ID under `draft_id` in its userInfo.
enum DraftNotifications {
    static let category = "DRAFT_CONFIRM"
    static let confirmAction = "DRAFT_SEND"
    static let discardAction = "DRAFT_DISCARD"
    static let draftIDKey = "draft_id"

    static func registerCategories() {
        let confirm = UNNotificationAction(
            identifier: confirmAction, title: "Send", options: [.authenticationRequired]
        )
        let discard = UNNotificationAction(
            identifier: discardAction, title: "Discard", options: [.destructive]
        )
        let draftCategory = UNNotificationCategory(
            identifier: category, actions: [confirm, discard], intentIdentifiers: [], options: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([draftCategory])
    }

    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func identifier(for draftID: String) -> String { "draft-\(draftID)" }

    /// Posts a local notification for each draft that has not been announced
    /// yet. Returns how many were posted.
    static func announce(_ drafts: [Draft]) async -> Int {
        let center = UNUserNotificationCenter.current()
        let defaults = UserDefaults.standard
        let pendingIDs = Set(drafts.map(\.id))
        var announced = Set(defaults.stringArray(forKey: "hub.announcedDrafts") ?? [])
        announced.formIntersection(pendingIDs)   // forget drafts that are no longer pending

        var posted = 0
        for draft in drafts where !announced.contains(draft.id) {
            let content = UNMutableNotificationContent()
            content.title = draft.recipient.map { "Send to \($0)?" } ?? "Send this message?"
            if let channel = draft.channel { content.subtitle = channel }
            content.body = draft.body
            content.sound = .default
            content.categoryIdentifier = category
            content.userInfo = [draftIDKey: draft.id]
            let request = UNNotificationRequest(identifier: identifier(for: draft.id), content: content, trigger: nil)
            if (try? await center.add(request)) != nil {
                announced.insert(draft.id)
                posted += 1
            }
        }
        defaults.set(Array(announced), forKey: "hub.announcedDrafts")
        return posted
    }

    static func clear(draftID: String) {
        UNUserNotificationCenter.current()
            .removeDeliveredNotifications(withIdentifiers: [identifier(for: draftID)])
    }
}
