import Foundation

enum MatchSummaryMapper {
    nonisolated private static let undefinedTeamName = "A Definir"

    nonisolated static func map(_ response: MatchResponse) -> MatchSummary? {
        guard let startTime = response.beginAt else {
            return nil
        }

        let opponents = response.opponents.compactMap(\.opponent)
        let homeTeam = opponents.first ?? OpponentResponse(
            id: nil,
            name: undefinedTeamName,
            imageURL: nil
        )
        let awayTeam = opponents.dropFirst().first ?? OpponentResponse(
            id: nil,
            name: undefinedTeamName,
            imageURL: nil
        )

        return MatchSummary(
            id: response.id,
            league: LeagueSummary(
                name: leagueName(from: response),
                imageURL: response.league?.imageURL
            ),
            homeTeam: TeamSummary(
                id: homeTeam.id,
                name: sanitizedName(homeTeam.name) ?? undefinedTeamName,
                imageURL: homeTeam.imageURL
            ),
            awayTeam: TeamSummary(
                id: awayTeam.id,
                name: sanitizedName(awayTeam.name) ?? undefinedTeamName,
                imageURL: awayTeam.imageURL
            ),
            status: mapStatus(response.status),
            startTime: startTime
        )
    }

    nonisolated private static func mapStatus(_ value: String) -> MatchStatus {
        switch value.lowercased() {
        case "running":
            return .inProgress
        case "finished":
            return .ended
        default:
            return .scheduled
        }
    }

    nonisolated private static func leagueName(from response: MatchResponse) -> String {
        let leagueName = response.league?.name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let serieName = response.serie?.fullName?.trimmingCharacters(in: .whitespacesAndNewlines)
            ?? response.serie?.name?.trimmingCharacters(in: .whitespacesAndNewlines)

        let parts: [String] = [leagueName, serieName].compactMap { value -> String? in
            guard let value, !value.isEmpty else {
                return nil
            }

            return value
        }

        return parts.isEmpty ? "Unknown League" : parts.joined(separator: " ")
    }

    nonisolated private static func sanitizedName(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }

        return value
    }
}
