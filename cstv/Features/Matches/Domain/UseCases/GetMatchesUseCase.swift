import Foundation

struct GetMatchesUseCase {
    private let repository: MatchesRepository
    private let calendar: Calendar

    init(
        repository: MatchesRepository,
        calendar: Calendar = .current
    ) {
        self.repository = repository
        self.calendar = calendar
    }

    func executeRunningMatches() async throws -> [MatchSummary] {
        let matches = try await repository.fetchRunningMatches()
        return normalized(matches)
    }
    
    func executeUpcomingMatches(page: Int, pageSize: Int) async throws -> [MatchSummary] {
        let matches = try await repository.fetchUpcomingMatches(
            page: page,
            pageSize: pageSize
        )
        return normalized(matches)
    }

    private func normalized(_ matches: [MatchSummary]) -> [MatchSummary] {
        let currentDay = calendar.startOfDay(for: Date())

        return matches
            .filter { $0.startTime >= currentDay }
            .sorted(by: sortMatches)
    }

    private func sortMatches(lhs: MatchSummary, rhs: MatchSummary) -> Bool {
        if lhs.status.priority != rhs.status.priority {
            return lhs.status.priority < rhs.status.priority
        }

        return lhs.startTime < rhs.startTime
    }
}
