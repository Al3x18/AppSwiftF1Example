import SwiftF1Telemetry
import SwiftUI

struct CacheFooter: View {
    let client: F1Client
    @State private var cacheSizeMB: Double = 0
    @State private var isClearing = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "internaldrive")
                .font(.caption2)
                .foregroundStyle(.tertiary)

            Text(String(format: "Cache: %.1f MB", cacheSizeMB))
                .font(.caption2)
                .foregroundStyle(.tertiary)

            Spacer()

            Button {
                Task {
                    isClearing = true
                    try? await client.clearCache()
                    await refreshSize()
                    isClearing = false
                }
            } label: {
                HStack(spacing: 4) {
                    if isClearing {
                        ProgressView().controlSize(.mini)
                    }
                    Text(isClearing ? "Clearing…" : "Clear Cache")
                        .font(.caption2)
                }
                .foregroundStyle(.secondary)
            }
            .disabled(isClearing || cacheSizeMB == 0)
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
        .task { await refreshSize() }
    }

    private func refreshSize() async {
        let bytes = computeCacheBytes()
        cacheSizeMB = Double(bytes) / (1_024 * 1_024)
    }

    private nonisolated func computeCacheBytes() -> Int64 {
        let dir = F1Client.Configuration.default.cacheDirectory
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: dir, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        var total: Int64 = 0
        for case let url as URL in enumerator {
            if let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                total += Int64(size)
            }
        }
        return total
    }
}
