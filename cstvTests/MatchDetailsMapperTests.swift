import XCTest
@testable import cstv

@MainActor
final class MatchDetailsMapperTests: XCTestCase {
    func testMapUsesTeamDetailsAndBuildsPlayerSummaries() throws {
        let match = makeMatchResponse(
            opponents: [
                MatchOpponentResponse(
                    opponent: OpponentResponse(id: "team-1", name: "Home Summary", imageURL: nil)
                ),
                MatchOpponentResponse(
                    opponent: OpponentResponse(id: "team-2", name: "Away Summary", imageURL: nil)
                )
            ],
            status: "finished"
        )

        let homeTeam = TeamDetailsResponse(
            id: "team-1",
            name: "  Loud  ",
            players: [
                PlayerDetailsResponse(
                    id: "player-1",
                    nickname: "  Tuyz ",
                    firstName: "Arthur",
                    lastName: "Fischer"
                ),
                PlayerDetailsResponse(
                    id: "player-2",
                    nickname: nil,
                    firstName: nil,
                    lastName: "Solo"
                )
            ]
        )
        let awayTeam = TeamDetailsResponse(
            id: "team-2",
            name: "   ",
            players: []
        )

        let details = try MatchDetailsMapper.map(
            match: match,
            homeTeam: homeTeam,
            awayTeam: awayTeam
        )

        XCTAssertEqual(details.status, .ended)
        XCTAssertEqual(details.homeTeam.name, "Loud")
        XCTAssertEqual(details.homeTeam.players[0], PlayerSummary(
            id: "player-1",
            nickname: "Tuyz",
            name: "Arthur Fischer",
            imageURL: nil
        ))
        XCTAssertEqual(details.homeTeam.players[1], PlayerSummary(
            id: "player-2",
            nickname: "",
            name: "Solo",
            imageURL: nil
        ))
        XCTAssertEqual(details.awayTeam.name, "Away Summary")
    }

    func testMapThrowsInvalidResponseWhenMatchCannotProduceSummary() {
        let match = makeMatchResponse(beginAt: nil)

        XCTAssertThrowsError(
            try MatchDetailsMapper.map(
                match: match,
                homeTeam: nil,
                awayTeam: nil
            )
        ) { error in
            guard case .invalidResponse = error as? NetworkError else {
                return XCTFail("Expected invalidResponse, got \(error)")
            }
        }
    }
}
