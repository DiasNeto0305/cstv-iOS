import Foundation

struct MatchListViewState {
    var title: String
    var isLoading: Bool
    var matches: [MatchSummary]
    var isLoadingNextPage: Bool
    var errorMessage: String?

    static let initial = MatchListViewState(
        title: "Partidas",
        isLoading: false,
        matches: [],
        isLoadingNextPage: false,
        errorMessage: nil
    )
}
