import SwiftUI

struct CheckWXSettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @Bindable var model: ATISAppModel
    @State private var apiKey = ""
    @State private var isShowingDeleteConfirmation = false
    @FocusState private var isAPIKeyFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("ui.checkwx.key.placeholder", text: $apiKey)
                        .focused($isAPIKeyFocused)
                        .textContentType(.password)
                        .autocorrectionDisabled()
#if os(iOS)
                        .textInputAutocapitalization(.never)
#endif
                        .submitLabel(.done)
                        .onSubmit(save)
                } header: {
                    Text("ui.checkwx.key.section")
                } footer: {
                    Text("ui.checkwx.key.note")
                }

                Section {
                    Link("ui.checkwx.key.getLink", destination: URL(string: "https://www.checkwxapi.com/")!)
                }

                Section {
                    Button("ui.checkwx.key.save", action: save)
                        .frame(maxWidth: .infinity)
                        .buttonStyle(.glassProminent)
                        .disabled(apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if model.hasCheckWXAPIKey {
                        Button("ui.checkwx.key.delete.saved", role: .destructive) {
                            isShowingDeleteConfirmation = true
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                apiKey = model.checkWXAPIKey ?? ""
            }
            .onTapGesture {
                isAPIKeyFocused = false
            }
            .navigationTitle("ui.checkwx.title")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("ui.action.done") {
                        dismiss()
                    }
                }
            }
            .confirmationDialog(
                "ui.checkwx.key.confirmDelete",
                isPresented: $isShowingDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("ui.checkwx.key.delete", role: .destructive) {
                    if model.deleteCheckWXAPIKey() {
                        apiKey = ""
                        dismiss()
                    }
                }
                Button("ui.action.cancel", role: .cancel) {}
            }
        }
    }

    private func save() {
        isAPIKeyFocused = false
        if model.saveCheckWXAPIKey(apiKey) {
            dismiss()
        }
    }
}
