import SwiftUI

struct ActivityView: View {
    @EnvironmentObject private var activity: ActivityLog

    var body: some View {
        NavigationStack {
            Group {
                if activity.entries.isEmpty {
                    ContentUnavailableView(
                        "Nothing yet",
                        systemImage: "clock",
                        description: Text("Forwarded messages and confirmed sends are listed here.")
                    )
                } else {
                    List(activity.entries) { entry in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Image(systemName: entry.succeeded ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                    .foregroundStyle(entry.succeeded ? .green : .orange)
                                Text(entry.title).font(.subheadline.weight(.medium))
                                Spacer()
                                Text(entry.date, format: .dateTime.hour().minute())
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            if !entry.detail.isEmpty {
                                Text(entry.detail).font(.caption).foregroundStyle(.secondary).lineLimit(3)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Activity")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear") { activity.clear() }
                        .disabled(activity.entries.isEmpty)
                }
            }
        }
    }
}
