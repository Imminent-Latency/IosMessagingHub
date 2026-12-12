import Foundation
import HubKit

enum HubConfigurationError: LocalizedError {
    case notConfigured

    var errorDescription: String? {
        "Set the hub address in the app's Settings tab first."
    }
}

/// User configuration: hub address and device name in UserDefaults, the
/// access token in the Keychain. Nothing is baked into the build.
enum HubSettings {
    private static let defaults = UserDefaults.standard
    private static let tokenAccount = "hub-token"

    static var endpoint: String {
        get { defaults.string(forKey: "hub.endpoint") ?? "" }
        set { defaults.set(newValue.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "hub.endpoint") }
    }

    static var token: String {
        get { KeychainStore.read(tokenAccount) ?? "" }
        set { KeychainStore.write(newValue.trimmingCharacters(in: .whitespacesAndNewlines), account: tokenAccount) }
    }

    static var deviceName: String {
        get { defaults.string(forKey: "hub.deviceName") ?? "iPhone" }
        set { defaults.set(newValue, forKey: "hub.deviceName") }
    }

    /// Hex APNs token from the last successful registration, if any.
    static var apnsToken: String? {
        get { defaults.string(forKey: "hub.apnsToken") }
        set { defaults.set(newValue, forKey: "hub.apnsToken") }
    }

    static var endpointURL: URL? {
        guard let url = URL(string: endpoint), let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https", url.host != nil else { return nil }
        return url
    }
}

/// Hands out one `HubClient` per configuration so repeated intent runs in the
/// same process reuse the MCP session instead of re-handshaking.
actor HubClientProvider {
    static let shared = HubClientProvider()

    private var cached: (key: String, client: HubClient)?

    func client() throws -> HubClient {
        guard let url = HubSettings.endpointURL else { throw HubConfigurationError.notConfigured }
        let token = HubSettings.token
        let key = url.absoluteString + "\n" + token
        if let cached, cached.key == key { return cached.client }
        let client = HubClient(endpoint: url, token: token.isEmpty ? nil : token)
        cached = (key, client)
        return client
    }
}
