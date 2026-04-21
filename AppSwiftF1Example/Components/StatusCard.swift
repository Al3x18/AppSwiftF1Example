import SwiftUI

struct StatusCard: View {
    let isLoading: Bool
    let errorMessage: String?

    var body: some View {
        if isLoading {
            HStack(spacing: 12) {
                ProgressView()
                Text("Fetching telemetry data…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .appCard(cornerRadius: 20)
        }

        if let err = errorMessage {
            VStack(alignment: .leading, spacing: 4) {
                Label("Error", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(.red)
                Text(err)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .appCard(cornerRadius: 20)
        }
    }
}
