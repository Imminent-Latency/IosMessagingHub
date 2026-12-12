import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import HubKit

/// Scripted MCP server: answers each JSON-RPC method with a canned result.
final class StubTransport: HTTPTransport, @unchecked Sendable {
    struct Recorded {
        let method: String
        let headers: [String: String]
        let params: JSONValue?
    }

    private let lock = NSLock()
    private var _recorded: [Recorded] = []
    var recorded: [Recorded] { lock.lock(); defer { lock.unlock() }; return _recorded }

    private func record(_ entry: Recorded) {
        lock.lock(); defer { lock.unlock() }
        _recorded.append(entry)
    }

    var toolResults: [String: String] = [:]   // tool name -> raw JSON `result`
    var useSSE = false
    var sessionID: String? = "sess-1"
    var failNextToolCallWith: Int?
    var unauthorized = false

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let body = try JSONDecoder().decode(JSONValue.self, from: request.httpBody ?? Data())
        let method = body["method"]?.stringValue ?? ""
        var headers: [String: String] = [:]
        for (key, value) in request.allHTTPHeaderFields ?? [:] { headers[key.lowercased()] = value }
        record(Recorded(method: method, headers: headers, params: body["params"]))

        if unauthorized { return respond(401, "", [:]) }
        guard case .number(let id)? = body["id"] else { return respond(202, "", [:]) }

        let result: String
        headers = [:]
        switch method {
        case "initialize":
            result = #"{"protocolVersion":"2025-06-18","capabilities":{},"serverInfo":{"name":"hub","version":"1"}}"#
            if let sessionID { headers["Mcp-Session-Id"] = sessionID }
        case "tools/list":
            result = #"{"tools":[{"name":"ingest_message"},{"name":"list_pending_drafts"}]}"#
        case "tools/call":
            if let status = failNextToolCallWith {
                failNextToolCallWith = nil
                return respond(status, "gone", [:])
            }
            let name = body["params"]?["name"]?.stringValue ?? ""
            result = toolResults[name] ?? #"{"content":[{"type":"text","text":"ok"}]}"#
        default:
            return respond(200, #"{"jsonrpc":"2.0","id":\#(Int(id)),"error":{"code":-32601,"message":"nope"}}"#, [:])
        }

        let message = #"{"jsonrpc":"2.0","id":\#(Int(id)),"result":\#(result)}"#
        if useSSE {
            headers["Content-Type"] = "text/event-stream"
            let stream = "event: message\r\ndata: {\"jsonrpc\":\"2.0\",\"method\":\"notifications/progress\"}\r\n\r\nevent: message\r\ndata: \(message)\r\n\r\n"
            return respond(200, stream, headers)
        }
        headers["Content-Type"] = "application/json"
        return respond(200, message, headers)
    }

    private func respond(_ status: Int, _ body: String, _ headers: [String: String]) -> (Data, HTTPURLResponse) {
        let response = HTTPURLResponse(
            url: URL(string: "http://hub.test/mcp")!, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers
        )!
        return (Data(body.utf8), response)
    }
}

final class HubKitTests: XCTestCase {
    private func makeClient(_ stub: StubTransport) -> HubClient {
        HubClient(mcp: MCPClient(endpoint: URL(string: "http://hub.test/mcp")!, bearerToken: "secret", transport: stub))
    }

    func testForwardPerformsHandshakeThenCallsIngestTool() async throws {
        let stub = StubTransport()
        let client = makeClient(stub)
        try await client.forward(IncomingMessage(source: "messages", sender: "Alex", body: "Dinner at 7?"))
        try await client.forward(IncomingMessage(source: "messages", body: "second"))

        XCTAssertEqual(stub.recorded.map(\.method),
                       ["initialize", "notifications/initialized", "tools/call", "tools/call"])
        let call = stub.recorded[2]
        XCTAssertEqual(call.headers["authorization"], "Bearer secret")
        XCTAssertEqual(call.headers["mcp-session-id"], "sess-1")
        XCTAssertEqual(call.headers["mcp-protocol-version"], "2025-06-18")
        XCTAssertEqual(call.params?["name"], .string("ingest_message"))
        XCTAssertEqual(call.params?["arguments"]?["sender"], .string("Alex"))
        XCTAssertEqual(call.params?["arguments"]?["body"], .string("Dinner at 7?"))
        XCTAssertNotNil(call.params?["arguments"]?["received_at"]?.stringValue)
    }

    func testDraftsFromStructuredContentOverSSE() async throws {
        let stub = StubTransport()
        stub.useSSE = true
        stub.toolResults["list_pending_drafts"] =
            #"{"content":[],"structuredContent":{"drafts":["# +
            #"{"id":"d1","channel":"imessage","recipient":"Alex","body":"On my way","created_at":"2026-12-01T10:00:00Z"},"# +
            #"{"id":42,"body":"numeric id"}]}}"#
        let drafts = try await makeClient(stub).pendingDrafts()
        XCTAssertEqual(drafts.map(\.id), ["d1", "42"])
        XCTAssertEqual(drafts[0].recipient, "Alex")
        XCTAssertNotNil(drafts[0].createdAt)
        XCTAssertNil(drafts[1].channel)
    }

    func testDraftsFromJSONTextContent() async throws {
        let stub = StubTransport()
        stub.toolResults["list_pending_drafts"] =
            #"{"content":[{"type":"text","text":"[{\"id\":\"a\",\"body\":\"hi\"}]"}]}"#
        let drafts = try await makeClient(stub).pendingDrafts()
        XCTAssertEqual(drafts, [Draft(id: "a", body: "hi")])
    }

    func testResolveSendsDecision() async throws {
        let stub = StubTransport()
        try await makeClient(stub).resolve(draftID: "d1", decision: .approve)
        let args = stub.recorded.last?.params?["arguments"]
        XCTAssertEqual(args?["draft_id"], .string("d1"))
        XCTAssertEqual(args?["decision"], .string("approve"))
    }

    func testToolErrorIsThrown() async {
        let stub = StubTransport()
        stub.toolResults["resolve_draft"] = #"{"content":[{"type":"text","text":"draft expired"}],"isError":true}"#
        do {
            try await makeClient(stub).resolve(draftID: "d1", decision: .approve)
            XCTFail("expected an error")
        } catch {
            XCTAssertEqual(error as? MCPError, .tool(message: "draft expired"))
        }
    }

    func testExpiredSessionIsReestablishedOnce() async throws {
        let stub = StubTransport()
        let client = makeClient(stub)
        try await client.forward(IncomingMessage(source: "messages", body: "one"))
        stub.failNextToolCallWith = 404
        try await client.forward(IncomingMessage(source: "messages", body: "two"))
        XCTAssertEqual(stub.recorded.map(\.method), [
            "initialize", "notifications/initialized", "tools/call",
            "tools/call", "initialize", "notifications/initialized", "tools/call",
        ])
    }

    func testUnauthorized() async {
        let stub = StubTransport()
        stub.unauthorized = true
        do {
            _ = try await makeClient(stub).pendingDrafts()
            XCTFail("expected an error")
        } catch {
            XCTAssertEqual(error as? MCPError, .unauthorized)
        }
    }

    func testStatusReportsMissingTools() async throws {
        let status = try await makeClient(StubTransport()).status()
        XCTAssertEqual(status.missingTools, ["resolve_draft", "register_device"])
    }
}
