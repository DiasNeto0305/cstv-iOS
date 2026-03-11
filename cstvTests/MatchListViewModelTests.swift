import XCTest
@testable import cstv

@MainActor
final class MatchListViewModelTests: XCTestCase {
    func testLoadIfNeededLoadsOnceAndMergesWithoutDuplicates() async {
        let repository = MatchesRepositorySpy()
        repository.runningMatchesResult = .success([
            makeMatchSummary(id: "live-1", status: .inProgress)
        ])
        repository.upcomingMatchesByPage[1] = .success([
            makeMatchSummary(id: "live-1", status: .scheduled),
            makeMatchSummary(id: "upcoming-1", status: .scheduled)
        ])

        let viewModel = MatchListViewModel(
            getMatchesUseCase: GetMatchesUseCase(
                repository: repository,
                calendar: utcCalendar
            )
        )

        await viewModel.loadIfNeeded()
        await viewModel.loadIfNeeded()

        XCTAssertFalse(viewModel.state.isLoading)
        XCTAssertNil(viewModel.state.errorMessage)
        XCTAssertEqual(viewModel.state.matches.map(\.id), ["live-1", "upcoming-1"])
        XCTAssertEqual(repository.fetchRunningMatchesCallCount, 1)
        XCTAssertEqual(repository.upcomingRequests, [UpcomingRequest(page: 1, pageSize: 20)])
    }

    func testLoadIfNeededSetsErrorWhenInitialFetchFails() async {
        let repository = MatchesRepositorySpy()
        repository.runningMatchesResult = .failure(StubError.expectedFailure)

        let viewModel = MatchListViewModel(
            getMatchesUseCase: GetMatchesUseCase(
                repository: repository,
                calendar: utcCalendar
            )
        )

        await viewModel.loadIfNeeded()

        XCTAssertFalse(viewModel.state.isLoading)
        XCTAssertTrue(viewModel.state.matches.isEmpty)
        XCTAssertEqual(viewModel.state.errorMessage, StubError.expectedFailure.localizedDescription)
    }

    func testLoadNextPageIfNeededFetchesNextUpcomingPageNearThreshold() async {
        let repository = MatchesRepositorySpy()
        repository.runningMatchesResult = .success([])
        repository.upcomingMatchesByPage[1] = .success(
            (1...20).map { index in
                makeMatchSummary(
                    id: "page-1-\(index)",
                    startTime: makeUTCDate(hour: 12, minute: index)
                )
            }
        )
        repository.upcomingMatchesByPage[2] = .success([
            makeMatchSummary(id: "page-2-1", startTime: makeUTCDate(hour: 13, minute: 1)),
            makeMatchSummary(id: "page-2-2", startTime: makeUTCDate(hour: 13, minute: 2))
        ])

        let viewModel = MatchListViewModel(
            getMatchesUseCase: GetMatchesUseCase(
                repository: repository,
                calendar: utcCalendar
            )
        )

        await viewModel.loadIfNeeded()
        let triggerItem = viewModel.state.matches[15]

        await viewModel.loadNextPageIfNeeded(currentItem: triggerItem)

        XCTAssertFalse(viewModel.state.isLoadingNextPage)
        XCTAssertEqual(repository.upcomingRequests, [
            UpcomingRequest(page: 1, pageSize: 20),
            UpcomingRequest(page: 2, pageSize: 20)
        ])
        XCTAssertEqual(viewModel.state.matches.count, 22)
        XCTAssertEqual(viewModel.state.matches.suffix(2).map(\.id), ["page-2-1", "page-2-2"])
    }
}
