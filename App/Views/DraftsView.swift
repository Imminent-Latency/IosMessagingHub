import HubKit
import SwiftUI

struct DraftsView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack {
            Group {
                if !model.isConfigured {
                    ContentUnavailableView {
                        Label("Hub not set up", systemImage: "server.rack")
                    } description: {
                        Text("Add your hub's address to start confirming sends.")
                    } actions: {
                        Button("Open Settings") { model.selectedTab = .settings }
                    }
                } else if model.drafts.isEmpty {
                    ContentUnavailableView(
                        "No drafts waiting",
                        systemImage: "checkmark.circle",
                        description: Text(model.errorMessage ?? "Messages the hub drafts for you appear here to confirm.")
                    )
                } else {
                    List {
                        if let error = model.errorMessage {
                            Text(error).font(.footnote).foregroundStyle(.red)
                        }
                        ForEach(model.drafts) { draft in
                            DraftRow(draft: draft)
                        }
                    }
                }
            }
            .navigationTitle("Drafts")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if model.isLoading {
                        ProgressView()
                    } else {
                        Button {
                            Task { await model.refresh() }
                        } label: {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }
                        .disabled(!model.isConfigured)
                    }
                }
            }
            .refreshable { await model.refresh() }
        }
    }
}

private struct DraftRow: View {
    @EnvironmentObject private var model: AppModel
    let draft: Draft
    @State private var isWorking = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(draft.recipient ?? "Unknown recipient").font(.headline)
                Spacer()
                if let channel = draft.channel {
                    Text(channel).font(.caption).foregroundStyle(.secondary)
                }
            }
            Text(draft.body)
            HStack {
                Button("Send") { resolve(.approve) }
                    .buttonStyle(.borderedProminent)
                Button("Discard", role: .destructive) { resolve(.reject) }
                    .buttonStyle(.bordered)
                if isWorking { ProgressView() }
            }
            .disabled(isWorking)
        }
        .padding(.vertical, 4)
    }

    private func resolve(_ decision: DraftDecision) {
        isWorking = true
        Task {
            await model.resolve(draftID: draft.id, decision: decision)
            isWorking = false
        }
    }
}
