import Foundation

struct MatchDetailsViewState {
    let match: MatchSummary
    var isLoading: Bool
    var details: MatchDetails?
    var errorMessage: String?

    static func initial(match: MatchSummary) -> MatchDetailsViewState {
        MatchDetailsViewState(
            match: match,
            isLoading: false,
            details: nil,
            errorMessage: nil
        )
    }
}
