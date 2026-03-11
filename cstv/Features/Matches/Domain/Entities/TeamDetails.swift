import Foundation

struct TeamDetails: Equatable, Sendable {
    let id: String?
    let name: String
    let imageURL: URL?
    let players: [PlayerSummary]
}
