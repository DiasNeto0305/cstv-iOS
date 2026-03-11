import Foundation

struct GetMatchDetailsUseCase {
    private let repository: MatchesRepository

    init(repository: MatchesRepository) {
        self.repository = repository
    }

    func execute(matchID: String) async throws -> MatchDetails {
        try await repository.fetchMatchDetails(matchID: matchID)
    }
}
