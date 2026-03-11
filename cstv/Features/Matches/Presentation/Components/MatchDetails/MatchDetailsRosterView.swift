import SwiftUI

struct MatchDetailsRosterView: View {
    let details: MatchDetails
    let horizontalPadding: CGFloat

    private let columnSpacing = AppSpacing.mediumSmall
    
    private var homePlayers: [PlayerSummary] {
        details.homeTeam.players.filter(isDisplayable)
    }
    
    private var awayPlayers: [PlayerSummary] {
        details.awayTeam.players.filter(isDisplayable)
    }

    var body: some View {
        VStack(spacing: AppSpacing.large) {
            ForEach(Array(0..<rowCount), id: \.self) { index in
                HStack(spacing: columnSpacing) {
                    PlayerCardView(player: player(at: index, in: homePlayers), side: .left)
                    PlayerCardView(player: player(at: index, in: awayPlayers), side: .right)
                }
            }
        }
        .padding(.top, 2)
        .padding(.horizontal, -horizontalPadding)
    }

    private var rowCount: Int {
        max(homePlayers.count, awayPlayers.count)
    }

    private func player(at index: Int, in players: [PlayerSummary]) -> PlayerSummary? {
        guard players.indices.contains(index) else {
            return nil
        }

        return players[index]
    }
    
    private func isDisplayable(_ player: PlayerSummary) -> Bool {
        player.nickname.nonEmpty != nil || player.name.nonEmpty != nil
    }
}

private extension String {
    var nonEmpty: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
