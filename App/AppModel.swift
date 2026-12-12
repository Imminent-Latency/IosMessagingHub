import Foundation
import HubKit

@MainActor
final class AppModel: ObservableObject {
    static let shared = AppModel()

    enum Tab: Hashable { case drafts, activity, settings }

    @Published var selectedTab: Tab = .drafts
    @Published private(set) var drafts: [Draft] = []
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    var isConfigured: Bool { HubSettings.endpointURL != nil }

    func refresh() async {
        guard isConfigured else {
            drafts = []
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            drafts = try await HubClientProvider.shared.client().pendingDrafts()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Approves or rejects a draft on the hub. Returns whether it succeeded.
    @discardableResult
    func resolve(draftID: String, decision: DraftDecision) async -> Bool {
        let verb = decision == .approve ? "Confirmed send" : "Discarded draft"
        do {
            try await HubClientProvider.shared.client().resolve(draftID: draftID, decision: decision)
            drafts.removeAll { $0.id == draftID }
            DraftNotifications.clear(draftID: draftID)
            ActivityLog.shared.record(verb, detail: draftID)
            return true
        } catch {
            errorMessage = error.localizedDescription
            ActivityLog.shared.record("\(verb) failed", detail: error.localizedDescription, succeeded: false)
            return false
        }
    }

    /// Sends the APNs token to the hub so it can push draft notifications.
    func registerDeviceIfPossible() async {
        guard isConfigured, let token = HubSettings.apnsToken else { return }
        #if DEBUG
        let environment = "development"
        #else
        let environment = "production"
        #endif
        do {
            try await HubClientProvider.shared.client()
                .registerDevice(apnsToken: token, environment: environment, name: HubSettings.deviceName)
            ActivityLog.shared.record("Registered for push", detail: environment)
        } catch {
            ActivityLog.shared.record("Push registration failed", detail: error.localizedDescription, succeeded: false)
        }
    }
}
