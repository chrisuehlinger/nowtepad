import Foundation

struct NowtepadModel: Identifiable, Codable {
    let id: UUID
    var name: String
    let createdAt: Date
    var nowteIDs: [UUID]
}
