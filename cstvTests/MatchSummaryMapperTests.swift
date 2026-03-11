import XCTest
@testable import cstv

@MainActor
final class MatchSummaryMapperTests: XCTestCase {
    func testMapReturnsNilWhenBeginAtIsMissing() {
        let response = makeMatchResponse(beginAt: nil)

        let summary = MatchSummaryMapper.map(response)

        XCTAssertNil(summary)
    }

    func testMapBuildsLeagueNameSanitizesTeamsAndMapsStatus() {
        let response = makeMatchResponse(
            leagueName: "  LTA  ",
            serieName: "Split 1",
            serieFullName: "  South  ",
            opponents: [
                MatchOpponentResponse(
                    opponent: OpponentResponse(id: "team-1", name: "  FURIA  ", imageURL: nil)
                ),
                MatchOpponentResponse(
                    opponent: OpponentResponse(id: "team-2", name: "  MIBR  ", imageURL: nil)
                )
            ],
            status: "running"
        )

        let summary = MatchSummaryMapper.map(response)

        XCTAssertEqual(summary?.league.name, "LTA South")
        XCTAssertEqual(summary?.homeTeam.name, "FURIA")
        XCTAssertEqual(summary?.awayTeam.name, "MIBR")
        XCTAssertEqual(summary?.status, .inProgress)
    }

    func testMapAppliesFallbacksForMissingLeagueAndOpponents() {
        let response = makeMatchResponse(
            leagueName: "   ",
            serieName: " ",
            serieFullName: nil,
            opponents: [],
            status: "not_started"
        )

        let summary = MatchSummaryMapper.map(response)

        XCTAssertEqual(summary?.league.name, "Unknown League")
        XCTAssertEqual(summary?.homeTeam.name, "A Definir")
        XCTAssertEqual(summary?.awayTeam.name, "A Definir")
        XCTAssertEqual(summary?.status, .scheduled)
    }
}
