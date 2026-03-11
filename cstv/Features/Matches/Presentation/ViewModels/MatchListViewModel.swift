import Combine
import Foundation

@MainActor
final class MatchListViewModel: ObservableObject {
    @Published private(set) var state = MatchListViewState.initial

    private let getMatchesUseCase: GetMatchesUseCase
    private var hasLoaded = false
    private var runningMatches: [MatchSummary] = []
    private var upcomingMatches: [MatchSummary] = []
    private var nextUpcomingPage = 1
    private var hasMoreUpcomingPages = true
    private let upcomingPageSize = 20
    private let paginationThreshold = 5

    init(getMatchesUseCase: GetMatchesUseCase) {
        self.getMatchesUseCase = getMatchesUseCase
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }

        hasLoaded = true
        await load(showFullScreenLoader: state.matches.isEmpty)
    }

    func retry() async {
        hasLoaded = true
        await load(showFullScreenLoader: state.matches.isEmpty)
    }

    func refresh() async {
        hasLoaded = true
        await load(showFullScreenLoader: false)
    }
    
    func loadNextPageIfNeeded(currentItem: MatchSummary) async {
        guard shouldLoadNextPage(for: currentItem) else {
            return
        }

        state.isLoadingNextPage = true

        do {
            let nextPageMatches = try await getMatchesUseCase.executeUpcomingMatches(
                page: nextUpcomingPage,
                pageSize: upcomingPageSize
            )
            upcomingMatches.append(contentsOf: nextPageMatches)
            nextUpcomingPage += 1
            hasMoreUpcomingPages = nextPageMatches.count == upcomingPageSize
            state.matches = mergedMatches()
        } catch {
            hasMoreUpcomingPages = false
        }

        state.isLoadingNextPage = false
    }

    private func load(showFullScreenLoader: Bool) async {
        if showFullScreenLoader {
            state.isLoading = true
        }

        state.errorMessage = nil

        do {
            async let running = getMatchesUseCase.executeRunningMatches()
            async let upcoming = getMatchesUseCase.executeUpcomingMatches(
                page: 1,
                pageSize: upcomingPageSize
            )

            runningMatches = try await running
            upcomingMatches = try await upcoming
            nextUpcomingPage = 2
            hasMoreUpcomingPages = upcomingMatches.count == upcomingPageSize
            state.matches = mergedMatches()
        } catch {
            if state.matches.isEmpty {
                state.errorMessage = error.localizedDescription
            }
        }

        state.isLoading = false
        state.isLoadingNextPage = false
    }
    
    private func shouldLoadNextPage(for match: MatchSummary) -> Bool {
        guard !state.isLoading,
              !state.isLoadingNextPage,
              hasMoreUpcomingPages,
              let index = upcomingMatches.firstIndex(where: { $0.id == match.id })
        else {
            return false
        }

        return index >= upcomingMatches.count - paginationThreshold
    }
    
    private func mergedMatches() -> [MatchSummary] {
        let runningIDs = Set(runningMatches.map(\.id))
        return runningMatches + upcomingMatches.filter { !runningIDs.contains($0.id) }
    }
}
