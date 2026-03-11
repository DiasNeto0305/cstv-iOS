import Foundation

final class MatchesRemoteDataSourceImpl: MatchesRemoteDataSource {
    private let httpClient: HTTPClient
    private let requestFactory: PandaScoreMatchesRequestFactory

    init(
        httpClient: HTTPClient,
        appConfiguration: AppConfiguration
    ) {
        self.httpClient = httpClient
        self.requestFactory = PandaScoreMatchesRequestFactory(
            appConfiguration: appConfiguration
        )
    }

    func fetchRunningMatches() async throws -> [MatchResponse] {
        try await fetchMatches(for: .running)
    }
    
    func fetchUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchResponse] {
        let request = try requestFactory.makeRequest(
            for: .upcoming,
            page: page,
            pageSize: pageSize
        )
        let data = try await httpClient.data(for: request)
        return try JSONDecoder.pandaScore.decode([MatchResponse].self, from: data)
    }

    func fetchMatch(matchID: String) async throws -> MatchResponse {
        let request = try requestFactory.makeMatchDetailsRequest(matchID: matchID)
        let data = try await httpClient.data(for: request)
        return try JSONDecoder.pandaScore.decode(MatchResponse.self, from: data)
    }

    func fetchTeamDetails(teamID: String) async throws -> TeamDetailsResponse {
        let request = try requestFactory.makeTeamDetailsRequest(teamID: teamID)
        let data = try await httpClient.data(for: request)
        return try JSONDecoder.pandaScore.decode(TeamDetailsResponse.self, from: data)
    }

    private func fetchMatches(for scope: MatchFeedScope) async throws -> [MatchResponse] {
        let request = try requestFactory.makeRequest(for: scope)
        let data = try await httpClient.data(for: request)
        return try JSONDecoder.pandaScore.decode([MatchResponse].self, from: data)
    }
}
