import Foundation

/// A message or notification captured on the phone and forwarded to the hub.
public struct IncomingMessage: Equatable, Sendable {
    /// Where it came from, e.g. "messages", "notification", "mail".
    public var source: String
    public var sender: String?
    /// App name or conversation/thread name, when the automation provides one.
    public var conversation: String?
    public var body: String
    public var receivedAt: Date
    public var device: String?

    public init(
        source: String,
        sender: String? = nil,
        conversation: String? = nil,
        body: String,
        receivedAt: Date = Date(),
        device: String? = nil
    ) {
        self.source = source
        self.sender = sender
        self.conversation = conversation
        self.body = body
        self.receivedAt = receivedAt
        self.device = device
    }

    var toolArguments: [String: JSONValue] {
        var args: [String: JSONValue] = [
            "source": .string(source),
            "body": .string(body),
            "received_at": .string(ISO8601DateFormatter().string(from: receivedAt)),
        ]
        if let sender, !sender.isEmpty { args["sender"] = .string(sender) }
        if let conversation, !conversation.isEmpty { args["conversation"] = .string(conversation) }
        if let device, !device.isEmpty { args["device"] = .string(device) }
        return args
    }
}

/// An outgoing message the hub has drafted and is holding for confirmation.
public struct Draft: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var channel: String?
    public var recipient: String?
    public var body: String
    public var createdAt: Date?

    public init(id: String, channel: String? = nil, recipient: String? = nil, body: String, createdAt: Date? = nil) {
        self.id = id
        self.channel = channel
        self.recipient = recipient
        self.body = body
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case id, channel, recipient, body
        case createdAt = "created_at"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        // Accept numeric IDs as well as strings.
        if let string = try? c.decode(String.self, forKey: .id) {
            id = string
        } else {
            id = String(try c.decode(Int.self, forKey: .id))
        }
        channel = try c.decodeIfPresent(String.self, forKey: .channel)
        recipient = try c.decodeIfPresent(String.self, forKey: .recipient)
        body = try c.decode(String.self, forKey: .body)
        if let raw = try c.decodeIfPresent(String.self, forKey: .createdAt) {
            createdAt = Draft.parseDate(raw)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encodeIfPresent(channel, forKey: .channel)
        try c.encodeIfPresent(recipient, forKey: .recipient)
        try c.encode(body, forKey: .body)
        if let createdAt {
            try c.encode(ISO8601DateFormatter().string(from: createdAt), forKey: .createdAt)
        }
    }

    static func parseDate(_ raw: String) -> Date? {
        let plain = ISO8601DateFormatter()
        if let date = plain.date(from: raw) { return date }
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return fractional.date(from: raw)
    }
}

public enum DraftDecision: String, Sendable {
    case approve
    case reject
}
