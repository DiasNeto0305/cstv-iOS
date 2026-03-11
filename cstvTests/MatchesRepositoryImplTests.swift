import XCTest
@testable import cstv

@MainActor
final class MatchesRepositoryImplTests: XCTestCase {
    func testFetchRunningMatchesMapsResponsesAndDropsInvalidItems() async throws {
        let remoteDataSource = MatchesRemoteDataSourceMock()
        remoteDataSource.runningMatchesResult = .success([
            makeMatchResponse(id: "valid-1", status: "running"),
            makeMatchResponse(id: "invalid", beginAt: nil),
            makeMatchResponse(id: "valid-2", status: "finished")
        ])

        let repository = MatchesRepositoryImpl(remoteDataSource: remoteDataSource)

        let matches = try await repository.fetchRunningMatches()

        XCTAssertEqual(matches.map(\.id), ["valid-1", "valid-2"])
        XCTAssertEqual(matches.map(\.status), [.inProgress, .ended])
        XCTAssertEqual(remoteDataSource.fetchRunningMatchesCallCount, 1)
    }

    func testFetchUpcomingMatchesForwardsPaginationParameters() async throws {
        let remoteDataSource = MatchesRemoteDataSourceMock()
        remoteDataSource.upcomingMatchesByPage[2] = .success([
            makeMatchResponse(id: "upcoming-1", status: "not_started")
        ])

        let repository = MatchesRepositoryImpl(remoteDataSource: remoteDataSource)

        let matches = try await repository.fetchUpcomingMatches(page: 2, pageSize: 30)

        XCTAssertEqual(matches.map(\.id), ["upcoming-1"])
        XCTAssertEqual(remoteDataSource.upcomingRequests, [
            UpcomingRequest(page: 2, pageSize: 30)
        ])
    }

    func testFetchMatchDetailsFetchesTeamsAndBuildsDetailedResult() async throws {
        let remoteDataSource = MatchesRemoteDataSourceMock()
        remoteDataSource.matchResult = .success(
            makeMatchResponse(
                id: "match-1",
                opponents: [
                    MatchOpponentResponse(
                        opponent: OpponentResponse(id: "team-1", name: "Home Summary", imageURL: nil)
                    ),
                    MatchOpponentResponse(
                        opponent: OpponentResponse(id: "team-2", name: "Away Summary", imageURL: nil)
                    )
                ],
                status: "running"
            )
        )
        remoteDataSource.teamDetailsByID["team-1"] = .success(
            makeTeamDetailsResponse(
                id: "team-1",
                name: "Team Liquid",
                players: [
                    PlayerDetailsResponse(
                        id: "player-1",
                        nickname: "YEKINDAR",
                        firstName: "Mareks",
                        lastName: "Galinskis"
                    )
                ]
            )
        )
        remoteDataSource.teamDetailsByID["team-2"] = .success(
            makeTeamDetailsResponse(
                id: "team-2",
                name: "MOUZ"
            )
        )

        let repository = MatchesRepositoryImpl(remoteDataSource: remoteDataSource)

        let details = try await repository.fetchMatchDetails(matchID: "match-1")

        XCTAssertEqual(remoteDataSource.fetchedMatchIDs, ["match-1"])
        XCTAssertEqual(Set(remoteDataSource.fetchedTeamIDs), Set(["team-1", "team-2"]))
        XCTAssertEqual(details.homeTeam.name, "Team Liquid")
        XCTAssertEqual(details.awayTeam.name, "MOUZ")
        XCTAssertEqual(details.homeTeam.players.first?.name, "Mareks Galinskis")
    }

    func testFetchMatchDetailsSkipsTeamRequestsWhenOpponentIDsAreMissing() async throws {
        let remoteDataSource = MatchesRemoteDataSourceMock()
        remoteDataSource.matchResult = .success(
            makeMatchResponse(
                id: "match-2",
                opponents: [
                    MatchOpponentResponse(
                        opponent: OpponentResponse(id: "", name: "Fallback Home", imageURL: nil)
                    ),
                    MatchOpponentResponse(
                        opponent: OpponentResponse(id: nil, name: "Fallback Away", imageURL: nil)
                    )
                ],
                status: "not_started"
            )
        )

        let repository = MatchesRepositoryImpl(remoteDataSource: remoteDataSource)

        let details = try await repository.fetchMatchDetails(matchID: "match-2")

        XCTAssertTrue(remoteDataSource.fetchedTeamIDs.isEmpty)
        XCTAssertEqual(details.homeTeam.name, "Fallback Home")
        XCTAssertEqual(details.awayTeam.name, "Fallback Away")
        XCTAssertEqual(details.homeTeam.players, [])
        XCTAssertEqual(details.awayTeam.players, [])
    }
}
