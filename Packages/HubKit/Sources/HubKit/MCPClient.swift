import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum MCPError: Error, Equatable, LocalizedError {
    case unauthorized
    case http(status: Int, body: String)
    case rpc(code: Int, message: String)
    case tool(message: String)
    case malformedResponse(String)

    public var errorDescription: String? {
        switch self {
        case .unauthorized: return "The hub rejected the access token."
        case .http(let status, let body): return "Hub returned HTTP \(status). \(body.prefix(200))"
        case .rpc(let code, let message): return "MCP error \(code): \(message)"
        case .tool(let message): return "Hub tool failed: \(message)"
        case .malformedResponse(let detail): return "Unexpected response from hub: \(detail)"
        }
    }
}

public struct MCPToolResult: Equatable, Sendable {
    /// Concatenated `text` content blocks.
    public var text: String
    public var structuredContent: JSONValue?
    public var isError: Bool
}

/// A small MCP client for the Streamable HTTP transport: `initialize`,
/// `tools/list` and `tools/call`, accepting plain JSON or SSE responses.
/// It does not open a server-to-client stream.
public actor MCPClient {
    public static let protocolVersion = "2025-06-18"

    private let endpoint: URL
    private let bearerToken: String?
    private let transport: HTTPTransport
    private let clientName: String
    private let clientVersion: String

    private var sessionID: String?
    private var negotiatedVersion: String?
    private var isInitialized = false
    private var nextID = 1

    public init(
        endpoint: URL,
        bearerToken: String? = nil,
        transport: HTTPTransport = URLSessionTransport(),
        clientName: String = "hub-companion-ios",
        clientVersion: String = "0.1.0"
    ) {
        self.endpoint = endpoint
        self.bearerToken = bearerToken
        self.transport = transport
        self.clientName = clientName
        self.clientVersion = clientVersion
    }

    // MARK: Public API

    public func listTools() async throws -> [String] {
        let result = try await withSession { try await self.request("tools/list", params: nil) }
        let tools = result["tools"]?.arrayValue ?? []
        return tools.compactMap { $0["name"]?.stringValue }
    }

    public func callTool(_ name: String, arguments: [String: JSONValue] = [:]) async throws -> MCPToolResult {
        let params: JSONValue = .object(["name": .string(name), "arguments": .object(arguments)])
        let result = try await withSession { try await self.request("tools/call", params: params) }
        let blocks = result["content"]?.arrayValue ?? []
        let text = blocks.compactMap { block -> String? in
            guard block["type"]?.stringValue == "text" else { return nil }
            return block["text"]?.stringValue
        }.joined(separator: "\n")
        let toolResult = MCPToolResult(
            text: text,
            structuredContent: result["structuredContent"],
            isError: result["isError"]?.boolValue ?? false
        )
        if toolResult.isError {
            throw MCPError.tool(message: text.isEmpty ? name : text)
        }
        return toolResult
    }

    // MARK: Session handling

    /// Runs `operation` inside an initialized session. If the server has
    /// dropped the session (HTTP 404), starts a new one and retries once.
    private func withSession(_ operation: () async throws -> JSONValue) async throws -> JSONValue {
        try await initializeIfNeeded()
        do {
            return try await operation()
        } catch MCPError.http(status: 404, _) where sessionID != nil {
            reset()
            try await initializeIfNeeded()
            return try await operation()
        }
    }

    private func reset() {
        sessionID = nil
        negotiatedVersion = nil
        isInitialized = false
    }

    private func initializeIfNeeded() async throws {
        guard !isInitialized else { return }
        let params: JSONValue = .object([
            "protocolVersion": .string(Self.protocolVersion),
            "capabilities": .object([:]),
            "clientInfo": .object(["name": .string(clientName), "version": .string(clientVersion)]),
        ])
        let result = try await request("initialize", params: params)
        negotiatedVersion = result["protocolVersion"]?.stringValue ?? Self.protocolVersion
        try await notify("notifications/initialized")
        isInitialized = true
    }

    // MARK: JSON-RPC over HTTP

    private struct Envelope: Encodable {
        let jsonrpc = "2.0"
        let id: Int?
        let method: String
        let params: JSONValue?
    }

    private struct Reply: Decodable {
        struct RPCError: Decodable {
            let code: Int
            let message: String
        }
        let id: JSONValue?
        let result: JSONValue?
        let error: RPCError?
    }

    private func makeRequest(_ envelope: Envelope) throws -> URLRequest {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.httpBody = try JSONEncoder().encode(envelope)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json, text/event-stream", forHTTPHeaderField: "Accept")
        if let bearerToken, !bearerToken.isEmpty {
            request.setValue("Bearer \(bearerToken)", forHTTPHeaderField: "Authorization")
        }
        if let sessionID {
            request.setValue(sessionID, forHTTPHeaderField: "Mcp-Session-Id")
        }
        if let negotiatedVersion {
            request.setValue(negotiatedVersion, forHTTPHeaderField: "MCP-Protocol-Version")
        }
        return request
    }

    private func checkStatus(_ response: HTTPURLResponse, _ data: Data) throws {
        switch response.statusCode {
        case 200..<300: return
        case 401, 403: throw MCPError.unauthorized
        default:
            throw MCPError.http(status: response.statusCode, body: String(decoding: data, as: UTF8.self))
        }
    }

    private func notify(_ method: String) async throws {
        let request = try makeRequest(Envelope(id: nil, method: method, params: nil))
        let (data, response) = try await transport.send(request)
        try checkStatus(response, data)
    }

    private func request(_ method: String, params: JSONValue?) async throws -> JSONValue {
        let id = nextID
        nextID += 1
        let request = try makeRequest(Envelope(id: id, method: method, params: params))
        let (data, response) = try await transport.send(request)
        try checkStatus(response, data)

        if let session = response.value(forHTTPHeaderField: "Mcp-Session-Id"), !session.isEmpty {
            sessionID = session
        }

        let contentType = response.value(forHTTPHeaderField: "Content-Type") ?? ""
        let payloads: [Data] = contentType.lowercased().contains("text/event-stream")
            ? Self.sseDataPayloads(data)
            : [data]

        let decoder = JSONDecoder()
        for payload in payloads {
            guard let reply = try? decoder.decode(Reply.self, from: payload),
                  reply.id == .number(Double(id)) else { continue }
            if let error = reply.error {
                throw MCPError.rpc(code: error.code, message: error.message)
            }
            return reply.result ?? .null
        }
        throw MCPError.malformedResponse("no JSON-RPC reply for \(method)")
    }

    /// Extracts the `data:` payload of each event in an SSE body.
    static func sseDataPayloads(_ data: Data) -> [Data] {
        let text = String(decoding: data, as: UTF8.self).replacingOccurrences(of: "\r\n", with: "\n")
        var payloads: [Data] = []
        var current: [String] = []
        func flush() {
            if !current.isEmpty {
                payloads.append(Data(current.joined(separator: "\n").utf8))
                current = []
            }
        }
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.isEmpty {
                flush()
            } else if line.hasPrefix("data:") {
                var value = line.dropFirst(5)
                if value.hasPrefix(" ") { value = value.dropFirst() }
                current.append(String(value))
            }
        }
        flush()
        return payloads
    }
}
