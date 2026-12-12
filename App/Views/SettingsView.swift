import HubKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel

    @State private var endpoint = HubSettings.endpoint
    @State private var token = HubSettings.token
    @State private var deviceName = HubSettings.deviceName
    @State private var testResult: TestResult?
    @State private var isTesting = false

    private enum TestResult {
        case ok(HubStatus)
        case failed(String)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("http://hub.your-tailnet.ts.net:8000/mcp", text: $endpoint)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Access token (optional)", text: $token)
                    TextField("Device name", text: $deviceName)
                } header: {
                    Text("Hub")
                } footer: {
                    Text("The MCP endpoint of your hub, reachable over Tailscale. The token is kept in the Keychain.")
                }

                Section {
                    Button {
                        Task { await saveAndTest() }
                    } label: {
                        HStack {
                            Text("Save and Test Connection")
                            if isTesting {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isTesting)

                    switch testResult {
                    case .ok(let status):
                        Label("Connected, \(status.availableTools.count) tools available", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        if !status.missingTools.isEmpty {
                            Text("The hub doesn't offer: \(status.missingTools.joined(separator: ", "))")
                                .font(.footnote)
                                .foregroundStyle(.orange)
                        }
                    case .failed(let message):
                        Label(message, systemImage: "xmark.octagon.fill")
                            .foregroundStyle(.red)
                    case nil:
                        EmptyView()
                    }
                }

                Section {
                    LabeledContent("Push token") {
                        Text(HubSettings.apnsToken.map { String($0.prefix(12)) + "…" } ?? "Not registered")
                    }
                    LabeledContent("Version") {
                        Text(Self.versionString)
                    }
                } header: {
                    Text("This Device")
                }
            }
            .navigationTitle("Settings")
        }
    }

    private static var versionString: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }

    private func saveAndTest() async {
        HubSettings.endpoint = endpoint
        HubSettings.token = token
        HubSettings.deviceName = deviceName
        isTesting = true
        defer { isTesting = false }
        do {
            let status = try await HubClientProvider.shared.client().status()
            testResult = .ok(status)
            await model.registerDeviceIfPossible()
            await model.refresh()
        } catch {
            testResult = .failed(error.localizedDescription)
        }
    }
}
