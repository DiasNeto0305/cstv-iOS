import Combine
import Foundation

@MainActor
final class MatchDetailsViewModel: ObservableObject {
    @Published private(set) var state: MatchDetailsViewState

    private let getMatchDetailsUseCase: GetMatchDetailsUseCase
    private var hasLoaded = false

    init(match: MatchSummary, getMatchDetailsUseCase: GetMatchDetailsUseCase) {
        self.state = MatchDetailsViewState.initial(match: match)
        self.getMatchDetailsUseCase = getMatchDetailsUseCase
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        hasLoaded = true
        await load()
    }

    func retry() async {
        await load()
    }

    private func load() async {
        state.isLoading = true
        state.errorMessage = nil

        do {
            state.details = try await getMatchDetailsUseCase.execute(matchID: state.match.id)
        } catch {
            state.errorMessage = error.localizedDescription
        }

        state.isLoading = false
    }
}
