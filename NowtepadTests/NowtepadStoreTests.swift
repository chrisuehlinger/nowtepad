import XCTest
@testable import Nowtepad

@MainActor
final class NowtepadStoreTests: XCTestCase {
    var store: NowtepadStore!
    var tempDir: URL!

    override func setUp() async throws {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        store = NowtepadStore(baseURL: tempDir)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: tempDir)
        store = nil
        tempDir = nil
    }

    // MARK: - Model Tests

    func testNowtepadModelCodable() throws {
        let model = NowtepadModel(id: UUID(), name: "Test", createdAt: Date(), nowteIDs: [UUID(), UUID()])
        let data = try JSONEncoder().encode(model)
        let decoded = try JSONDecoder().decode(NowtepadModel.self, from: data)
        XCTAssertEqual(model.id, decoded.id)
        XCTAssertEqual(model.name, decoded.name)
        XCTAssertEqual(model.nowteIDs, decoded.nowteIDs)
    }

    func testNowteModelCodable() throws {
        let model = NowteModel(id: UUID(), createdAt: Date())
        let data = try JSONEncoder().encode(model)
        let decoded = try JSONDecoder().decode(NowteModel.self, from: data)
        XCTAssertEqual(model.id, decoded.id)
    }

    func testUUIDUniqueness() {
        let ids = (0..<100).map { _ in UUID() }
        XCTAssertEqual(Set(ids).count, 100)
    }

    // MARK: - Store CRUD Tests

    func testCreateNowtepad() {
        let pad = store.createNowtepad(name: "My Pad")
        XCTAssertEqual(store.nowtepads.count, 1)
        XCTAssertEqual(store.nowtepads.first?.name, "My Pad")
        XCTAssertEqual(store.nowtepads.first?.id, pad.id)
    }

    func testDeleteNowtepad() {
        let pad = store.createNowtepad(name: "Delete Me")
        XCTAssertEqual(store.nowtepads.count, 1)
        store.deleteNowtepad(id: pad.id)
        XCTAssertEqual(store.nowtepads.count, 0)
    }

    func testRenameNowtepad() {
        let pad = store.createNowtepad(name: "Old Name")
        store.renameNowtepad(id: pad.id, newName: "New Name")
        XCTAssertEqual(store.nowtepads.first?.name, "New Name")
    }

    func testReorderNowtepads() {
        let pad1 = store.createNowtepad(name: "First")
        let pad2 = store.createNowtepad(name: "Second")
        let pad3 = store.createNowtepad(name: "Third")
        store.reorderNowtepads(from: IndexSet(integer: 2), to: 0)
        XCTAssertEqual(store.nowtepads[0].id, pad3.id)
        XCTAssertEqual(store.nowtepads[1].id, pad1.id)
        XCTAssertEqual(store.nowtepads[2].id, pad2.id)
    }

    func testAddNowte() {
        let pad = store.createNowtepad(name: "Pad")
        let imageData = Data([0xFF, 0xD8, 0xFF]) // minimal JPEG header
        let drawingData = Data([0x01, 0x02])
        let nowte = store.addNowte(to: pad.id, imageData: imageData, drawingData: drawingData)
        XCTAssertNotNil(nowte)
        XCTAssertEqual(store.nowtepads.first?.nowteIDs.count, 1)
    }

    func testDeleteNowte() {
        let pad = store.createNowtepad(name: "Pad")
        let imageData = Data([0xFF, 0xD8, 0xFF])
        let drawingData = Data([0x01, 0x02])
        let nowte = store.addNowte(to: pad.id, imageData: imageData, drawingData: drawingData)!
        store.deleteNowte(id: nowte.id, from: pad.id)
        XCTAssertEqual(store.nowtepads.first?.nowteIDs.count, 0)
    }

    func testReorderNowtes() {
        let pad = store.createNowtepad(name: "Pad")
        let n1 = store.addNowte(to: pad.id, imageData: Data([1]), drawingData: Data([1]))!
        let n2 = store.addNowte(to: pad.id, imageData: Data([2]), drawingData: Data([2]))!
        let n3 = store.addNowte(to: pad.id, imageData: Data([3]), drawingData: Data([3]))!
        store.reorderNowtes(in: pad.id, from: IndexSet(integer: 2), to: 0)
        let ids = store.nowtepads.first!.nowteIDs
        XCTAssertEqual(ids[0], n3.id)
        XCTAssertEqual(ids[1], n1.id)
        XCTAssertEqual(ids[2], n2.id)
    }

    func testPersistenceRoundtrip() async throws {
        store.createNowtepad(name: "Persisted")
        // Wait for save to complete
        try await Task.sleep(for: .milliseconds(500))

        let store2 = NowtepadStore(baseURL: tempDir)
        await store2.loadNowtepads()
        XCTAssertEqual(store2.nowtepads.count, 1)
        XCTAssertEqual(store2.nowtepads.first?.name, "Persisted")
    }
}
