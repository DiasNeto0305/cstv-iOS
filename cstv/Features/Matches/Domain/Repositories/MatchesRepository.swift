import Foundation

protocol MatchesRepository {
    func fetchRunningMatches() async throws -> [MatchSummary]
    func fetchUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchSummary]
    func fetchMatchDetails(matchID: String) async throws -> MatchDetails
}
