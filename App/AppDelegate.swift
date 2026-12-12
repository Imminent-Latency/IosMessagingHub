import UIKit
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        DraftNotifications.registerCategories()
        Task { @MainActor in
            if await DraftNotifications.requestAuthorization() {
                application.registerForRemoteNotifications()
            }
        }
        return true
    }

    // MARK: Remote notification registration

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        HubSettings.apnsToken = deviceToken.map { String(format: "%02x", $0) }.joined()
        Task { await AppModel.shared.registerDeviceIfPossible() }
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        // Expected on builds signed without the push entitlement; local
        // notifications from the Check Drafts shortcut still work.
        Task { @MainActor in
            ActivityLog.shared.record("Push unavailable", detail: error.localizedDescription, succeeded: false)
        }
    }

    // MARK: UNUserNotificationCenterDelegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        let draftID = userInfo[DraftNotifications.draftIDKey].map { "\($0)" }
        let action = response.actionIdentifier

        Task { @MainActor in
            defer { completionHandler() }
            let model = AppModel.shared
            switch action {
            case DraftNotifications.confirmAction:
                if let draftID { await model.resolve(draftID: draftID, decision: .approve) }
            case DraftNotifications.discardAction:
                if let draftID { await model.resolve(draftID: draftID, decision: .reject) }
            default:
                // Plain tap: open the drafts list so the message can be read in full.
                model.selectedTab = .drafts
                await model.refresh()
            }
        }
    }
}
