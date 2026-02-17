import SwiftUI

struct ManagementView: View {
    @EnvironmentObject var store: NowtepadStore
    @State private var showingNoteTaking = false
    @State private var activeNowtepadID: UUID?
    @State private var renamingNowtepad: NowtepadModel?
    @State private var renameText = ""

    var body: some View {
        List {
            ForEach(store.nowtepads) { nowtepad in
                NavigationLink(value: nowtepad.id) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(nowtepad.name)
                                .font(.headline)
                            Text("\(nowtepad.nowteIDs.count) nowtes")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(nowtepad.createdAt, style: .date)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                .accessibilityIdentifier("nowtepad-\(nowtepad.id)")
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        store.deleteNowtepad(id: nowtepad.id)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        renameText = nowtepad.name
                        renamingNowtepad = nowtepad
                    } label: {
                        Label("Rename", systemImage: "pencil")
                    }
                    .tint(.orange)
                }
            }
            .onMove { source, destination in
                store.reorderNowtepads(from: source, to: destination)
            }
        }
        .navigationTitle("Nowtepads")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    let nowtepad = store.createNowtepad(name: "Nowtepad \(store.nowtepads.count + 1)")
                    activeNowtepadID = nowtepad.id
                    showingNoteTaking = true
                } label: {
                    Label("Record", systemImage: "record.circle")
                }
                .accessibilityIdentifier("record-button")
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
                    .accessibilityIdentifier("edit-button")
            }
        }
        .alert("Rename Nowtepad", isPresented: .init(
            get: { renamingNowtepad != nil },
            set: { if !$0 { renamingNowtepad = nil } }
        )) {
            TextField("Name", text: $renameText)
            Button("Cancel", role: .cancel) { renamingNowtepad = nil }
            Button("Rename") {
                if let pad = renamingNowtepad {
                    store.renameNowtepad(id: pad.id, newName: renameText)
                }
                renamingNowtepad = nil
            }
        }
        .fullScreenCover(isPresented: $showingNoteTaking) {
            NoteTakingView(nowtepadID: activeNowtepadID)
                .environmentObject(store)
        }
        .task {
            await store.loadNowtepads()
        }
    }
}
