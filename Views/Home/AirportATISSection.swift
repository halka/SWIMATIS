import SwiftUI

struct AirportATISSection: View {
    let airport: String
    let messages: [ATISMessage]
    let fetchedAt: Date?

    @State private var isExpanded = true

    private var export: ATISExport {
        ATISExport(title: String(format: String(localized: "export.atis.title"), airport), messages: messages, fetchedAt: fetchedAt)
    }

    private var firstMessage: ATISMessage? {
        messages.first
    }

    private var informationCode: String {
        guard let firstMessage else { return "—" }
        if let reportName = firstMessage.source.reportName { return reportName }
        guard !firstMessage.isClosed else { return "—" }
        return firstMessage.informationCode ?? "—"
    }

    private var statusText: String {
        guard let firstMessage else { return "—" }
        return firstMessage.isClosed ? "CLOSE" : firstMessage.issueTimeGroup ?? "—"
    }

    var body: some View {
        Section {
            DisclosureGroup(isExpanded: $isExpanded) {
                ForEach(messages) { message in
                    ATISMessageRow(message: message, fetchedAt: fetchedAt)
                        .padding(.leading, 4)
                }
            } label: {
                HStack(spacing: 10) {
                    Text(informationCode)
                        .font(firstMessage?.source.reportName == nil ? .largeTitle.weight(.bold).monospaced() : .title2.weight(.bold).monospaced())
                        .foregroundStyle(.tint)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityLabel(firstMessage?.source.displayName ?? String(localized: "ui.atis.informationCode.accessibilityLabel"))
                        .accessibilityValue(informationCode)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Text(airport)
                                .font(.title.weight(.bold))
                                .foregroundStyle(.primary)

                            Text(statusText)
                                .font(.title2.italic())
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }

                        if let fetchedAt {
                            Text(
                                String(format: String(localized: "ui.atis.count.fetchedAt"), messages.count, fetchedAt.formatted(date: .abbreviated, time: .shortened))
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        } else {
                            Text(String(format: String(localized: "ui.atis.count"), messages.count))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer(minLength: 0)

                    Menu {
                        ATISShareMenu(export: export)
                    } label: {
                        Label("ui.share.action", systemImage: "square.and.arrow.up")
                            .font(.title2)
                            .labelStyle(.iconOnly)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(String(format: String(localized: "ui.atis.share.airport.accessibilityLabel"), airport))
                }
                .padding(.vertical, 1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .tint(.blue)
            .animation(.snappy, value: isExpanded)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
            .accessibilityHint(isExpanded ? String(localized: "ui.atis.disclosure.collapseHint") : String(localized: "ui.atis.disclosure.expandHint"))
        }
    }

}

private struct ATISMessageRow: View {
    let message: ATISMessage
    let fetchedAt: Date?

    private var export: ATISExport {
        ATISExport(
            title: String(format: String(localized: "export.weather.title"), message.airport),
            messages: [message],
            fetchedAt: fetchedAt
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(message.rawText)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)

            if message.source.reportName != nil {
                Label(message.source.displayName, systemImage: "cloud.sun")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Spacer()
                Menu {
                    ATISShareMenu(export: export)
                } label: {
                    Label("ui.share.action", systemImage: "square.and.arrow.up")
                        .font(.title3)
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .controlSize(.regular)
                .accessibilityLabel(String(format: String(localized: "ui.atis.share.message.accessibilityLabel"), message.airport))
                .accessibilityHint("ui.share.accessibilityHint")
            }
        }
        .padding(.vertical, 6)
        .contextMenu {
            ATISShareMenu(export: export)
        }
    }
}
