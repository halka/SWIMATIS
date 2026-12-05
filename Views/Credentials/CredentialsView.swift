import SwiftUI

struct CredentialsView: View {
    private enum Field: Hashable {
        case userID
        case password
    }

    @Environment(\.dismiss) private var dismiss

    @Bindable var model: ATISAppModel
    let isInitialSetup: Bool

    @State private var userID = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("ui.credentials.email.placeholder", text: $userID)
                        .focused($focusedField, equals: .userID)
                        .textContentType(.username)
                        .credentialInputBehavior()

                    SecureField("ui.credentials.password.placeholder", text: $password)
                        .focused($focusedField, equals: .password)

                        .textContentType(.password)
                        .submitLabel(.done)
                        .onSubmit(saveCredentials)
                } header: {
                    Text("ui.credentials.swim.section")
                } footer: {
                    Text("ui.credentials.keychain.note")
                }

                Section {
                    Button(action: saveCredentials) {
                        Text(
                            isInitialSetup ? "ui.credentials.save.start" : "ui.credentials.save.update"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(userID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                focusedField = nil
            }
            .navigationTitle(isInitialSetup ? "ui.credentials.title.setup" : "ui.credentials.title.settings")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                if !isInitialSetup {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("ui.action.cancel") {
                            dismiss()
                        }
                    }
                }
            }
        }
        .interactiveDismissDisabled(isInitialSetup)
    }

    private func saveCredentials() {
        guard !userID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !password.isEmpty else { return }

        focusedField = nil
        if model.saveCredentials(userID: userID, password: password),
           !isInitialSetup {
            dismiss()
        }
    }
}

private extension View {
    @ViewBuilder
    func credentialInputBehavior() -> some View {
#if os(iOS)
        textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.emailAddress)
#else
        autocorrectionDisabled()
#endif
    }
}
