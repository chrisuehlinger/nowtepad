import SwiftUI

struct NowtepadViewerView: View {
    @EnvironmentObject var store: NowtepadStore
    @State private var showingNoteTaking = false
    @State private var selectedNowteID: UUID?
    let nowtepadID: UUID

    private var nowtepad: NowtepadModel? {
        store.nowtepads.first { $0.id == nowtepadID }
    }

    var body: some View {
        Group {
            if let nowtepad {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(nowtepad.nowteIDs, id: \.self) { nowteID in
                            NowteCardView(nowteID: nowteID)
                                .onTapGesture {
                                    selectedNowteID = nowteID
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        store.deleteNowte(id: nowteID, from: nowtepadID)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .accessibilityIdentifier("nowte-\(nowteID)")
                        }
                    }
                    .padding()
                }
                .navigationTitle(nowtepad.name)
            } else {
                ContentUnavailableView("Nowtepad not found", systemImage: "questionmark.folder")
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingNoteTaking = true
                } label: {
                    Label("Record", systemImage: "record.circle")
                }
                .accessibilityIdentifier("record-button")
            }
        }
        .fullScreenCover(isPresented: $showingNoteTaking) {
            NoteTakingView(nowtepadID: nowtepadID)
                .environmentObject(store)
        }
        .fullScreenCover(item: $selectedNowteID) { nowteID in
            NowteFullscreenView(nowteID: nowteID, nowtepadID: nowtepadID)
                .environmentObject(store)
        }
    }
}

extension UUID: @retroactive Identifiable {
    public var id: UUID { self }
}
