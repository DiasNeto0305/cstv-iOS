import Foundation

struct PlayerSummary: Identifiable, Equatable, Sendable {
    let id: String
    let nickname: String
    let name: String
    let imageURL: URL?
}
