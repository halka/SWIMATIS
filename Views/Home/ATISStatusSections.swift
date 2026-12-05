import SwiftUI

struct ATISLoadingSection: View {
    var body: some View {
        Section {
            HStack(spacing: 12) {
                ProgressView()
                    .controlSize(.regular)
                Text("ui.atis.loading")
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 12)
            .accessibilityElement(children: .combine)
        }
    }
}

struct ATISEmptySection: View {
    let hasRequested: Bool

    var body: some View {
        Section {
            ContentUnavailableView(
                hasRequested ? "ui.atis.empty.title.requested" : "ui.atis.empty.title.initial",
                systemImage: hasRequested ? "antenna.radiowaves.left.and.right.slash" : "airplane.circle",
                description: Text(
                    hasRequested
                        ? "ui.atis.empty.message.requested"
                        : "ui.atis.empty.message.initial"
                )
            )
        }
    }
}
