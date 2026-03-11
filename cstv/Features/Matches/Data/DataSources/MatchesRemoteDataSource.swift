import Foundation

protocol MatchesRemoteDataSource {
    func fetchRunningMatches() async throws -> [MatchResponse]
    func fetchUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchResponse]
    func fetchMatch(matchID: String) async throws -> MatchResponse
    func fetchTeamDetails(teamID: String) async throws -> TeamDetailsResponse
}
