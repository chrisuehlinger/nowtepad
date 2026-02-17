import SwiftUI

@MainActor
class NowtepadStore: ObservableObject {
    @Published var nowtepads: [NowtepadModel] = []

    private let fileManager = FileManager.default
    private let customBaseURL: URL?

    init(baseURL: URL? = nil) {
        self.customBaseURL = baseURL
    }

    // MARK: - Storage Paths

    var baseURL: URL {
        if let custom = customBaseURL {
            return custom
        }
        if let icloudURL = fileManager.url(forUbiquityContainerIdentifier: nil)?
            .appendingPathComponent("Documents/Nowtepad") {
            return icloudURL
        }
        let local = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Nowtepad")
        return local
    }

    private var manifestURL: URL {
        baseURL.appendingPathComponent("nowtepads.json")
    }

    private var nowtesDirectoryURL: URL {
        baseURL.appendingPathComponent("nowtes")
    }

    func imageURL(for nowteID: UUID) -> URL {
        nowtesDirectoryURL.appendingPathComponent("\(nowteID.uuidString).jpg")
    }

    func drawingURL(for nowteID: UUID) -> URL {
        nowtesDirectoryURL.appendingPathComponent("\(nowteID.uuidString).drawing")
    }

    // MARK: - Directory Setup

    private func ensureDirectoriesExist() {
        try? fileManager.createDirectory(at: baseURL, withIntermediateDirectories: true)
        try? fileManager.createDirectory(at: nowtesDirectoryURL, withIntermediateDirectories: true)
    }

    // MARK: - Persistence

    func loadNowtepads() async {
        ensureDirectoriesExist()
        do {
            let loaded = try await Task.detached { [manifestURL] in
                guard FileManager.default.fileExists(atPath: manifestURL.path) else { return [] as [NowtepadModel] }
                let data = try Data(contentsOf: manifestURL)
                return try JSONDecoder().decode([NowtepadModel].self, from: data)
            }.value
            self.nowtepads = loaded
        } catch {
            self.nowtepads = []
        }
    }

    private func saveManifest() {
        Task.detached { [nowtepads = self.nowtepads, manifestURL] in
            let data = try JSONEncoder().encode(nowtepads)
            try data.write(to: manifestURL, options: .atomic)
        }
    }

    // MARK: - Nowtepad CRUD

    @discardableResult
    func createNowtepad(name: String) -> NowtepadModel {
        let nowtepad = NowtepadModel(
            id: UUID(),
            name: name,
            createdAt: Date(),
            nowteIDs: []
        )
        nowtepads.append(nowtepad)
        saveManifest()
        return nowtepad
    }

    func deleteNowtepad(id: UUID) {
        guard let index = nowtepads.firstIndex(where: { $0.id == id }) else { return }
        let nowtepad = nowtepads[index]
        for nowteID in nowtepad.nowteIDs {
            deleteNowteFiles(nowteID: nowteID)
        }
        nowtepads.remove(at: index)
        saveManifest()
    }

    func renameNowtepad(id: UUID, newName: String) {
        if let index = nowtepads.firstIndex(where: { $0.id == id }) {
            nowtepads[index].name = newName
            saveManifest()
        }
    }

    func reorderNowtepads(from source: IndexSet, to destination: Int) {
        nowtepads.move(fromOffsets: source, toOffset: destination)
        saveManifest()
    }

    // MARK: - Nowte CRUD

    @discardableResult
    func addNowte(to nowtepadID: UUID, imageData: Data, drawingData: Data) -> NowteModel? {
        guard let index = nowtepads.firstIndex(where: { $0.id == nowtepadID }) else {
            return nil
        }
        let nowte = NowteModel(id: UUID(), createdAt: Date())
        nowtepads[index].nowteIDs.append(nowte.id)
        saveManifest()

        let imgURL = imageURL(for: nowte.id)
        let drawURL = drawingURL(for: nowte.id)
        Task.detached {
            try? imageData.write(to: imgURL, options: .atomic)
            try? drawingData.write(to: drawURL, options: .atomic)
        }

        return nowte
    }

    func deleteNowte(id: UUID, from nowtepadID: UUID) {
        if let index = nowtepads.firstIndex(where: { $0.id == nowtepadID }) {
            nowtepads[index].nowteIDs.removeAll { $0 == id }
            saveManifest()
        }
        deleteNowteFiles(nowteID: id)
    }

    func reorderNowtes(in nowtepadID: UUID, from source: IndexSet, to destination: Int) {
        if let index = nowtepads.firstIndex(where: { $0.id == nowtepadID }) {
            nowtepads[index].nowteIDs.move(fromOffsets: source, toOffset: destination)
            saveManifest()
        }
    }

    // MARK: - File Access

    func loadImage(for nowteID: UUID) -> UIImage? {
        guard let data = try? Data(contentsOf: imageURL(for: nowteID)) else { return nil }
        return UIImage(data: data)
    }

    func loadDrawing(for nowteID: UUID) -> Data? {
        return try? Data(contentsOf: drawingURL(for: nowteID))
    }

    // MARK: - Helpers

    private func deleteNowteFiles(nowteID: UUID) {
        let imgURL = imageURL(for: nowteID)
        let drawURL = drawingURL(for: nowteID)
        Task.detached {
            try? FileManager.default.removeItem(at: imgURL)
            try? FileManager.default.removeItem(at: drawURL)
        }
    }
}
