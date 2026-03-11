import Foundation

enum MatchDetailsMapper {

    nonisolated static func map(
        match: MatchResponse,
        homeTeam: TeamDetailsResponse?,
        awayTeam: TeamDetailsResponse?
    ) throws -> MatchDetails {
        guard let summary = MatchSummaryMapper.map(match) else {
            throw NetworkError.invalidResponse
        }

        return MatchDetails(
            id: summary.id,
            league: summary.league,
            homeTeam: makeTeamDetails(summary: summary.homeTeam, response: homeTeam),
            awayTeam: makeTeamDetails(summary: summary.awayTeam, response: awayTeam),
            status: summary.status,
            startTime: summary.startTime
        )
    }

    private nonisolated static func makeTeamDetails(
        summary: TeamSummary,
        response: TeamDetailsResponse?
    ) -> TeamDetails {
        TeamDetails(
            id: response?.id ?? summary.id,
            name: response?.name?.nonEmpty ?? summary.name,
            imageURL: response?.imageURL ?? summary.imageURL,
            players: response?.players.map(mapPlayer) ?? []
        )
    }

    private nonisolated static func mapPlayer(_ response: PlayerDetailsResponse) -> PlayerSummary {
        let nickname = response.nickname?.nonEmpty ?? ""
        let parts = [response.firstName?.nonEmpty, response.lastName?.nonEmpty].compactMap { $0 }
        let fullName = parts.isEmpty ? "" : parts.joined(separator: " ")

        return PlayerSummary(
            id: response.id,
            nickname: nickname,
            name: fullName,
            imageURL: response.imageURL
        )
    }
}

private extension String {
    nonisolated var nonEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
