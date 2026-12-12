import Foundation

/// Names of the MCP tools the app calls on the hub. These are the app's side
/// of the contract; change them here if the server names its tools differently.
public struct HubToolNames: Equatable, Sendable {
    public var ingestMessage = "ingest_message"
    public var listPendingDrafts = "list_pending_drafts"
    public var resolveDraft = "resolve_draft"
    public var registerDevice = "register_device"

    public init() {}

    public var all: [String] { [ingestMessage, listPendingDrafts, resolveDraft, registerDevice] }
}

/// Result of a connection test from the Settings screen.
public struct HubStatus: Equatable, Sendable {
    public var availableTools: [String]
    public var missingTools: [String]
}

/// High-level operations the app performs against the messaging hub.
public struct HubClient: Sendable {
    private let mcp: MCPClient
    public let tools: HubToolNames

    public init(mcp: MCPClient, tools: HubToolNames = HubToolNames()) {
        self.mcp = mcp
        self.tools = tools
    }

    public init(endpoint: URL, token: String?, tools: HubToolNames = HubToolNames()) {
        self.init(mcp: MCPClient(endpoint: endpoint, bearerToken: token), tools: tools)
    }

    /// Connects and reports which of the expected tools the hub exposes.
    public func status() async throws -> HubStatus {
        let available = try await mcp.listTools()
        return HubStatus(
            availableTools: available,
            missingTools: tools.all.filter { !available.contains($0) }
        )
    }

    public func forward(_ message: IncomingMessage) async throws {
        _ = try await mcp.callTool(tools.ingestMessage, arguments: message.toolArguments)
    }

    public func pendingDrafts() async throws -> [Draft] {
        let result = try await mcp.callTool(tools.listPendingDrafts)
        return try Self.decodeDrafts(result)
    }

    public func resolve(draftID: String, decision: DraftDecision) async throws {
        _ = try await mcp.callTool(tools.resolveDraft, arguments: [
            "draft_id": .string(draftID),
            "decision": .string(decision.rawValue),
        ])
    }

    /// Tells the hub where to send push notifications for this phone.
    public func registerDevice(apnsToken: String, environment: String, name: String?) async throws {
        var args: [String: JSONValue] = [
            "apns_token": .string(apnsToken),
            "environment": .string(environment),
        ]
        if let name, !name.isEmpty { args["name"] = .string(name) }
        _ = try await mcp.callTool(tools.registerDevice, arguments: args)
    }

    /// Accepts drafts as `structuredContent` or as JSON in the text content,
    /// either a bare array or an object with a `drafts` array.
    static func decodeDrafts(_ result: MCPToolResult) throws -> [Draft] {
        var value = result.structuredContent
        if value == nil || value == .null {
            let trimmed = result.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { return [] }
            guard let parsed = try? JSONDecoder().decode(JSONValue.self, from: Data(trimmed.utf8)) else {
                throw MCPError.malformedResponse("draft list is not JSON")
            }
            value = parsed
        }
        let list = value?["drafts"] ?? value ?? .array([])
        guard case .array = list else {
            throw MCPError.malformedResponse("draft list has no `drafts` array")
        }
        do {
            return try list.decode([Draft].self)
        } catch {
            throw MCPError.malformedResponse("draft fields did not match: \(error)")
        }
    }
}
