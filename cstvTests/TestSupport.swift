import Foundation
@testable import cstv

struct UpcomingRequest: Equatable {
    let page: Int
    let pageSize: Int
}

enum StubError: LocalizedError {
    case expectedFailure

    var errorDescription: String? {
        "Stubbed failure"
    }
}

final class MatchesRepositorySpy: MatchesRepository {
    var runningMatchesResult: Result<[MatchSummary], Error> = .success([])
    var upcomingMatchesByPage: [Int: Result<[MatchSummary], Error>] = [:]
    var matchDetailsResult: Result<MatchDetails, Error> = .failure(StubError.expectedFailure)

    private(set) var fetchRunningMatchesCallCount = 0
    private(set) var upcomingRequests: [UpcomingRequest] = []
    private(set) var fetchedMatchDetailsIDs: [String] = []

    func fetchRunningMatches() async throws -> [MatchSummary] {
        fetchRunningMatchesCallCount += 1
        return try runningMatchesResult.get()
    }

    func fetchUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchSummary] {
        upcomingRequests.append(
            UpcomingRequest(page: page, pageSize: pageSize)
        )

        let result = upcomingMatchesByPage[page] ?? .success([])
        return try result.get()
    }

    func fetchMatchDetails(matchID: String) async throws -> MatchDetails {
        fetchedMatchDetailsIDs.append(matchID)
        return try matchDetailsResult.get()
    }
}

final class MatchesRemoteDataSourceMock: MatchesRemoteDataSource {
    var runningMatchesResult: Result<[MatchResponse], Error> = .success([])
    var upcomingMatchesByPage: [Int: Result<[MatchResponse], Error>] = [:]
    var matchResult: Result<MatchResponse, Error> = .failure(StubError.expectedFailure)
    var teamDetailsByID: [String: Result<TeamDetailsResponse, Error>] = [:]

    private(set) var fetchRunningMatchesCallCount = 0
    private(set) var upcomingRequests: [UpcomingRequest] = []
    private(set) var fetchedMatchIDs: [String] = []
    private(set) var fetchedTeamIDs: [String] = []

    func fetchRunningMatches() async throws -> [MatchResponse] {
        fetchRunningMatchesCallCount += 1
        return try runningMatchesResult.get()
    }

    func fetchUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchResponse] {
        upcomingRequests.append(
            UpcomingRequest(page: page, pageSize: pageSize)
        )

        let result = upcomingMatchesByPage[page] ?? .success([])
        return try result.get()
    }

    func fetchMatch(matchID: String) async throws -> MatchResponse {
        fetchedMatchIDs.append(matchID)
        return try matchResult.get()
    }

    func fetchTeamDetails(teamID: String) async throws -> TeamDetailsResponse {
        fetchedTeamIDs.append(teamID)
        let result = teamDetailsByID[teamID] ?? .failure(StubError.expectedFailure)
        return try result.get()
    }
}

func makeUTCDate(
    year: Int = 2026,
    month: Int = 3,
    day: Int = 11,
    hour: Int = 12,
    minute: Int = 0
) -> Date {
    var components = DateComponents()
    components.calendar = utcCalendar
    components.timeZone = utcCalendar.timeZone
    components.year = year
    components.month = month
    components.day = day
    components.hour = hour
    components.minute = minute
    return components.date ?? Date(timeIntervalSince1970: 0)
}

let utcCalendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
    return calendar
}()

func makeMatchSummary(
    id: String,
    status: MatchStatus = .scheduled,
    startTime: Date = makeUTCDate(),
    homeTeamName: String = "Home",
    awayTeamName: String = "Away"
) -> MatchSummary {
    MatchSummary(
        id: id,
        league: LeagueSummary(
            name: "League",
            imageURL: nil
        ),
        homeTeam: TeamSummary(
            id: "home-\(id)",
            name: homeTeamName,
            imageURL: nil
        ),
        awayTeam: TeamSummary(
            id: "away-\(id)",
            name: awayTeamName,
            imageURL: nil
        ),
        status: status,
        startTime: startTime
    )
}

func makeMatchDetails(
    id: String,
    startTime: Date = makeUTCDate()
) -> MatchDetails {
    MatchDetails(
        id: id,
        league: LeagueSummary(
            name: "League",
            imageURL: nil
        ),
        homeTeam: TeamDetails(
            id: "home-\(id)",
            name: "Home",
            imageURL: nil,
            players: []
        ),
        awayTeam: TeamDetails(
            id: "away-\(id)",
            name: "Away",
            imageURL: nil,
            players: []
        ),
        status: .scheduled,
        startTime: startTime
    )
}

func makeMatchResponse(
    id: String = "match-1",
    leagueName: String? = "League",
    serieName: String? = "Serie",
    serieFullName: String? = "Full Serie",
    opponents: [MatchOpponentResponse] = [
        MatchOpponentResponse(
            opponent: OpponentResponse(id: "team-1", name: "Home", imageURL: nil)
        ),
        MatchOpponentResponse(
            opponent: OpponentResponse(id: "team-2", name: "Away", imageURL: nil)
        )
    ],
    status: String = "running",
    beginAt: Date? = makeUTCDate()
) -> MatchResponse {
    MatchResponse(
        id: id,
        league: LeagueResponse(name: leagueName, imageURL: nil),
        serie: SerieResponse(name: serieName, fullName: serieFullName),
        opponents: opponents,
        status: status,
        beginAt: beginAt
    )
}

func makeTeamDetailsResponse(
    id: String,
    name: String? = nil,
    players: [PlayerDetailsResponse] = []
) -> TeamDetailsResponse {
    TeamDetailsResponse(
        id: id,
        name: name,
        players: players
    )
}
