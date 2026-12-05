import SwiftUI

struct ATISHomeView: View {
    @Bindable var model: ATISAppModel
    @State private var isShowingCredentials = false
    @State private var isShowingCheckWXSettings = false
    @State private var isShowingClearConfirmation = false
    @State private var selectedResultsTab = ResultsTab.atis
    @AppStorage("appAppearance") private var appearance: AppAppearance = .system
    @FocusState private var isLocationFieldFocused: Bool

    private var groupedMessages: [(airport: String, messages: [ATISMessage])] {
        let messagesByAirport = Dictionary(grouping: model.messages, by: \.airport)
        return model.resultLocationOrder.compactMap { airport in
            guard let messages = messagesByAirport[airport], !messages.isEmpty else { return nil }
            return (airport: airport, messages: messages)
        }
    }

    private var checkWXGroups: [(airport: String, messages: [ATISMessage])] {
        let messagesByAirport = Dictionary(grouping: model.checkWXMessages, by: \.airport)
        return model.resultLocationOrder.compactMap { airport in
            guard let messages = messagesByAirport[airport], !messages.isEmpty else { return nil }
            return (airport: airport, messages: messages)
        }
    }

    private var allResultsExport: ATISExport {
        ATISExport(
            title: String(localized: "export.results.title"),
            messages: model.messages,
            fetchedAt: model.lastFetchedAt
        )
    }

    var body: some View {
        NavigationStack {
            List {
                ATISRequestSection(
                    model: model,
                    isLocationFieldFocused: $isLocationFieldFocused
                )

                if model.hasRequested || model.isLoading {
                    Section {
                        Picker("Results", selection: $selectedResultsTab) {
                            Text("ATIS").tag(ResultsTab.atis)
                            Text("METAR / TAF").tag(ResultsTab.weather)
                        }
                        .pickerStyle(.segmented)
                        .listRowSeparator(.hidden)
                    }

                    if model.isLoading {
                        ATISLoadingSection()
                    } else if selectedResultsTab == .atis {
                        if groupedMessages.isEmpty {
                            ContentUnavailableView(
                                "No ATIS",
                                systemImage: "antenna.radiowaves.left.and.right.slash",
                                description: Text("No ATIS is currently available for the requested airports.")
                            )
                        } else {
                            ForEach(groupedMessages, id: \.airport) { group in
                                AirportATISSection(
                                    airport: group.airport,
                                    messages: group.messages,
                                    fetchedAt: model.lastFetchedAt
                                )
                            }
                        }
                    } else if checkWXGroups.isEmpty {
                        ContentUnavailableView(
                            "No METAR / TAF",
                            systemImage: "cloud.sun",
                            description: Text("No CheckWX weather reports are available for the requested airports.")
                        )
                    } else {
                        ForEach(checkWXGroups, id: \.airport) { group in
                            CheckWXAirportSection(airport: group.airport, messages: group.messages)
                        }
                    }
                } else {
                    ATISEmptySection(hasRequested: false)
                }
            }
            .listStyle(.inset)
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .refreshable {
                guard !model.isLoading, !model.normalizedLocations.isEmpty else { return }
                await model.fetch()
            }
            .onTapGesture {
                isLocationFieldFocused = false
            }
            .navigationSubtitle("ui.app.subtitle")
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    if !model.messages.isEmpty {
                        Menu {
                            ATISShareMenu(export: allResultsExport)
                        } label: {
                            Label("ui.share.all.label", systemImage: "square.and.arrow.up")
                        }
                        .accessibilityHint("ui.share.all.accessibilityHint")
                    }

                    if !model.messages.isEmpty || !model.checkWXMessages.isEmpty {
                        Menu {
                            Button("ui.results.refresh", systemImage: "arrow.clockwise") {
                                Task { await model.fetch() }
                            }

                            Button("ui.results.clear", systemImage: "trash", role: .destructive) {
                                isShowingClearConfirmation = true
                            }
                        } label: {
                            Label("ui.results.actions.label", systemImage: "ellipsis")
                        }
                    }

                    Menu("ui.settings.menu.label", systemImage: "ellipsis.circle") {
                        Picker("ui.appearance.label", selection: $appearance) {
                            ForEach(AppAppearance.allCases) { option in
                                Label(option.title, systemImage: option.systemImage)
                                    .tag(option)
                            }
                        }

                        Divider()

                        Button("ui.credentials.title.settings", systemImage: "person.badge.key") {
                            isShowingCredentials = true
                        }

                        Button("ui.checkwx.key.section", systemImage: "key") {
                            isShowingCheckWXSettings = true
                        }
                    }
                    .accessibilityHint("ui.settings.menu.accessibilityHint")
                }
            }
            .preferredColorScheme(appearance.colorScheme)
            .confirmationDialog(
                "ui.results.clear.confirmTitle",
                isPresented: $isShowingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("ui.results.clear.confirm", role: .destructive) {
                    model.clearResults()
                }
                Button("ui.action.cancel", role: .cancel) {}
            } message: {
                Text("ui.results.clear.confirmMessage")
            }
            .sheet(isPresented: $isShowingCredentials) {
                CredentialsView(model: model, isInitialSetup: false)
            }
            .sheet(isPresented: $isShowingCheckWXSettings) {
                CheckWXSettingsView(model: model)
            }
        }
    }
}

private enum ResultsTab {
    case atis
    case weather
}
