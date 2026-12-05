import SwiftUI

struct CheckWXAirportSection: View {
    let airport: String
    let messages: [ATISMessage]

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(messages) { message in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(message.source.reportName ?? message.source.displayName)
                            .font(.headline)
                            .foregroundStyle(.secondary)

                        Text(message.rawText)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.vertical, 6)
        } header: {
            Label(String(format: String(localized: "ui.checkwx.airport.header"), airport), systemImage: "cloud.sun")
        }
    }
}
