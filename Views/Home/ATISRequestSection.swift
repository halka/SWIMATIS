import SwiftUI

struct ATISRequestSection: View {
    @Bindable var model: ATISAppModel
    let isLocationFieldFocused: FocusState<Bool>.Binding

    var body: some View {
        Section {
            TextField(
                "ui.request.airports.placeholder",
                text: $model.locationsText,
                axis: .vertical
            )
            .focused(isLocationFieldFocused)
            .atisCodeInputBehavior()
            .submitLabel(.search)
            .onSubmit(requestATIS)
            .accessibilityLabel("ui.request.airports.accessibilityLabel")
            .accessibilityHint("ui.request.airports.accessibilityHint")
            
            LabeledContent("ui.request.count.label") {
                TextField("ui.request.count.placeholder", value: $model.requestedDisplayCount, format: .number)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .frame(width: 64)
                    .displayCountInputBehavior()
                    .accessibilityLabel("ui.request.count.accessibilityLabel")
                    .accessibilityHint("ui.request.count.accessibilityHint")
            }
            Button(action: requestATIS) {
                Text("ui.request.submit")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .disabled(model.isLoading || model.normalizedLocations.isEmpty)
        }
    }

    private func requestATIS() {
        isLocationFieldFocused.wrappedValue = false
        Task { await model.fetch() }
    }
}

private extension View {
    @ViewBuilder
    func atisCodeInputBehavior() -> some View {
#if os(iOS)
        textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .keyboardType(.asciiCapable)
#else
        autocorrectionDisabled()
#endif
    }

    @ViewBuilder
    func displayCountInputBehavior() -> some View {
#if os(iOS)
        keyboardType(.numberPad)
#endif
    }
}

#if os(iOS)

#endif
