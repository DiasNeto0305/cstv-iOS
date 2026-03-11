import Foundation

struct MatchSummary: Identifiable, Equatable, Sendable {
    let id: String
    let league: LeagueSummary
    let homeTeam: TeamSummary
    let awayTeam: TeamSummary
    let status: MatchStatus
    let startTime: Date
}
