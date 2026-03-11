import Foundation

struct MatchDetails: Equatable, Sendable {
    let id: String
    let league: LeagueSummary
    let homeTeam: TeamDetails
    let awayTeam: TeamDetails
    let status: MatchStatus
    let startTime: Date
}
