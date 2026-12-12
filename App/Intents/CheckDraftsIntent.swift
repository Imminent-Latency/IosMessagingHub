import AppIntents
import HubKit

/// Asks the hub for drafts awaiting confirmation and posts a notification for
/// each new one. This is the pull path, for when the hub isn't sending pushes.
struct CheckDraftsIntent: AppIntent {
    static var title: LocalizedStringResource = "Check Hub for Drafts"
    static var description = IntentDescription(
        "Fetches drafted messages waiting for your confirmation and notifies you about new ones.",
        categoryName: "Hub"
    )
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult & ReturnsValue<Int> {
        do {
            let drafts = try await HubClientProvider.shared.client().pendingDrafts()
            let posted = await DraftNotifications.announce(drafts)
            if posted > 0 {
                await ActivityLog.shared.record("New drafts", detail: "\(posted) waiting for confirmation")
            }
            return .result(value: drafts.count)
        } catch {
            await ActivityLog.shared.record("Draft check failed", detail: error.localizedDescription, succeeded: false)
            throw HubIntentError.wrap(error)
        }
    }
}

struct HubShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CheckDraftsIntent(),
            phrases: ["Check \(.applicationName) for drafts"],
            shortTitle: "Check Drafts",
            systemImageName: "tray.and.arrow.down"
        )
    }
}
