import Foundation

struct MatchesRepositoryImpl: MatchesRepository {
    private let remoteDataSource: MatchesRemoteDataSource

    init(remoteDataSource: MatchesRemoteDataSource) {
        self.remoteDataSource = remoteDataSource
    }

    func fetchRunningMatches() async throws -> [MatchSummary] {
        let response = try await remoteDataSource.fetchRunningMatches()
        return response.compactMap(MatchSummaryMapper.map)
    }
    
    func fetchUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchSummary] {
        let response = try await remoteDataSource.fetchUpcomingMatches(
            page: page,
            pageSize: pageSize
        )
        return response.compactMap(MatchSummaryMapper.map)
    }

    func fetchMatchDetails(matchID: String) async throws -> MatchDetails {
        let match = try await remoteDataSource.fetchMatch(matchID: matchID)
        let opponents = match.opponents.compactMap(\.opponent)

        async let homeTeam = fetchTeamDetails(for: opponents.first?.id)
        async let awayTeam = fetchTeamDetails(for: opponents.dropFirst().first?.id)

        return try MatchDetailsMapper.map(
            match: match,
            homeTeam: try await homeTeam,
            awayTeam: try await awayTeam
        )
    }

    private func fetchTeamDetails(for teamID: String?) async throws -> TeamDetailsResponse? {
        guard let teamID, !teamID.isEmpty else {
            return nil
        }

        return try await remoteDataSource.fetchTeamDetails(teamID: teamID)
    }
}
