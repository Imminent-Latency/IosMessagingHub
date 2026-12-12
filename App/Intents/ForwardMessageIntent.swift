import AppIntents
import HubKit

enum MessageSource: String, AppEnum {
    case messages
    case notification
    case mail
    case other

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Message Source"
    static var caseDisplayRepresentations: [MessageSource: DisplayRepresentation] = [
        .messages: "Messages",
        .notification: "Notification",
        .mail: "Mail",
        .other: "Other",
    ]
}

enum HubIntentError: Error, CustomLocalizedStringResourceConvertible {
    case notConfigured
    case failed(String)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .notConfigured: return "Open Hub and set the server address first."
        case .failed(let message): return "Hub request failed: \(message)"
        }
    }

    /// Maps any error from the hub client to one Shortcuts can display.
    static func wrap(_ error: Error) -> HubIntentError {
        if error is HubConfigurationError { return .notConfigured }
        return .failed(error.localizedDescription)
    }
}

/// The action a Shortcuts automation runs when a message or notification
/// arrives: hands the content to the hub and finishes without opening the app.
struct ForwardMessageIntent: AppIntent {
    static var title: LocalizedStringResource = "Forward Message to Hub"
    static var description = IntentDescription(
        "Sends an incoming message or notification to your messaging hub.",
        categoryName: "Hub"
    )
    static var openAppWhenRun = false

    @Parameter(title: "Message")
    var text: String

    @Parameter(title: "Sender")
    var sender: String?

    @Parameter(title: "Source", default: .messages)
    var source: MessageSource

    @Parameter(title: "App or Conversation")
    var conversation: String?

    static var parameterSummary: some ParameterSummary {
        Summary("Forward \(\.$text) from \(\.$sender) to hub") {
            \.$source
            \.$conversation
        }
    }

    func perform() async throws -> some IntentResult {
        let message = IncomingMessage(
            source: source.rawValue,
            sender: sender,
            conversation: conversation,
            body: text,
            device: HubSettings.deviceName
        )
        let label = sender ?? conversation ?? source.rawValue
        do {
            try await HubClientProvider.shared.client().forward(message)
            await ActivityLog.shared.record("Forwarded message", detail: label)
        } catch {
            await ActivityLog.shared.record(
                "Forward failed", detail: "\(label): \(error.localizedDescription)", succeeded: false
            )
            throw HubIntentError.wrap(error)
        }
        return .result()
    }
}
