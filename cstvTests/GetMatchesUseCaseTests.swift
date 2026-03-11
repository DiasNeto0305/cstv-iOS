import XCTest
@testable import cstv

@MainActor
final class GetMatchesUseCaseTests: XCTestCase {
    func testExecuteRunningMatchesFiltersPastMatchesAndSortsByPriorityThenStartTime() async throws {
        let repository = MatchesRepositorySpy()
        let startOfDay = utcCalendar.startOfDay(for: Date())

        repository.runningMatchesResult = .success([
            makeMatchSummary(
                id: "ended",
                status: .ended,
                startTime: startOfDay.addingTimeInterval(4_800)
            ),
            makeMatchSummary(
                id: "past",
                status: .scheduled,
                startTime: startOfDay.addingTimeInterval(-60)
            ),
            makeMatchSummary(
                id: "live-late",
                status: .inProgress,
                startTime: startOfDay.addingTimeInterval(3_600)
            ),
            makeMatchSummary(
                id: "scheduled",
                status: .scheduled,
                startTime: startOfDay.addingTimeInterval(2_400)
            ),
            makeMatchSummary(
                id: "live-early",
                status: .inProgress,
                startTime: startOfDay.addingTimeInterval(1_200)
            )
        ])

        let useCase = GetMatchesUseCase(
            repository: repository,
            calendar: utcCalendar
        )

        let matches = try await useCase.executeRunningMatches()

        XCTAssertEqual(matches.map(\.id), ["live-early", "live-late", "scheduled", "ended"])
    }

    func testExecuteUpcomingMatchesForwardsPaginationParameters() async throws {
        let repository = MatchesRepositorySpy()
        repository.upcomingMatchesByPage[3] = .success([
            makeMatchSummary(id: "next-page")
        ])

        let useCase = GetMatchesUseCase(
            repository: repository,
            calendar: utcCalendar
        )

        let matches = try await useCase.executeUpcomingMatches(page: 3, pageSize: 40)

        XCTAssertEqual(matches.map(\.id), ["next-page"])
        XCTAssertEqual(repository.upcomingRequests, [UpcomingRequest(page: 3, pageSize: 40)])
    }
}
