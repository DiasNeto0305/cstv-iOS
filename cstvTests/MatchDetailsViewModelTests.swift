import XCTest
@testable import cstv

@MainActor
final class MatchDetailsViewModelTests: XCTestCase {
    func testLoadIfNeededLoadsDetailsOnlyOnce() async {
        let repository = MatchesRepositorySpy()
        repository.matchDetailsResult = .success(makeMatchDetails(id: "match-1"))

        let viewModel = MatchDetailsViewModel(
            match: makeMatchSummary(id: "match-1"),
            getMatchDetailsUseCase: GetMatchDetailsUseCase(repository: repository)
        )

        await viewModel.loadIfNeeded()
        await viewModel.loadIfNeeded()

        XCTAssertFalse(viewModel.state.isLoading)
        XCTAssertEqual(viewModel.state.details?.id, "match-1")
        XCTAssertNil(viewModel.state.errorMessage)
        XCTAssertEqual(repository.fetchedMatchDetailsIDs, ["match-1"])
    }

    func testRetryClearsPreviousErrorAndLoadsDetails() async {
        let repository = MatchesRepositorySpy()
        repository.matchDetailsResult = .failure(StubError.expectedFailure)

        let viewModel = MatchDetailsViewModel(
            match: makeMatchSummary(id: "match-2"),
            getMatchDetailsUseCase: GetMatchDetailsUseCase(repository: repository)
        )

        await viewModel.loadIfNeeded()
        repository.matchDetailsResult = .success(makeMatchDetails(id: "match-2"))
        await viewModel.retry()

        XCTAssertFalse(viewModel.state.isLoading)
        XCTAssertEqual(viewModel.state.details?.id, "match-2")
        XCTAssertNil(viewModel.state.errorMessage)
        XCTAssertEqual(repository.fetchedMatchDetailsIDs, ["match-2", "match-2"])
    }
}
