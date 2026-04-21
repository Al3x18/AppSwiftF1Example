import Charts
import SwiftUI

// MARK: - Card Styling

extension View {
    func appCard(cornerRadius: CGFloat = 20) -> some View {
        self
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.secondary.opacity(0.15), lineWidth: 0.6)
            )
    }
}

// MARK: - Chart Card

struct ChartCard<C: View>: View {
    let title: String
    let unit: String
    @ViewBuilder let chart: () -> C

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            chart()
                .frame(height: 180)
        }
        .padding(20)
        .appCard(cornerRadius: 24)
    }
}

// MARK: - Stat Chip

struct StatChip: View {
    let title: String
    let value: String
    let driver: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(driver)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
            }
            Text(title.uppercased())
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .appCard()
    }
}

// MARK: - Query Field

struct QueryMenuField<C: View>: View {
    let title: String
    let selectionText: String
    var isDisabled = false
    @ViewBuilder let menuContent: () -> C

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            Menu {
                menuContent()
            } label: {
                HStack(spacing: 8) {
                    Text(selectionText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .font(compactFont)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 12)
                .background(.fill.tertiary, in: .rect(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .disabled(isDisabled)
        }
    }

    private var compactFont: Font {
        selectionText.count > 22 ? .callout : .subheadline
    }
}
