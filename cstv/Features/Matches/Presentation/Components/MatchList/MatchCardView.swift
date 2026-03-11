import SwiftUI

struct MatchCardView: View {
    let match: MatchSummary

    var body: some View {
        VStack(spacing: 0) {
            topBadgeRow
            teamsRow
            divider
            leagueRow
        }
        .frame(height: 176)
        .frame(maxWidth: .infinity)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppSpacing.medium))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        "\(match.homeTeam.name) contra \(match.awayTeam.name), \(match.league.name), \(badgeTitle)"
    }

    private var topBadgeRow: some View {
        HStack {
            Spacer()

            MatchStatusBadgeView(
                title: badgeTitle,
                isLive: match.status == .inProgress
            )
        }
        .frame(height: 25)
    }

    private var teamsRow: some View {
        HStack(spacing: AppSpacing.mediumLarge) {
            MatchTeamView(team: match.homeTeam)
            versusLabel
            MatchTeamView(team: match.awayTeam)
        }
        .padding(.horizontal, AppSpacing.mediumSmall)
        .frame(height: 119)
    }

    private var versusLabel: some View {
        Text("vs")
            .font(.system(size: 12))
            .foregroundStyle(AppColors.secondaryText)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.divider)
            .frame(height: 1)
    }

    private var leagueRow: some View {
        MatchLeagueRowView(league: match.league)
    }

    private var badgeTitle: String {
        if match.status == .inProgress {
            return "AGORA"
        }

        return MatchCardDateFormatter.makeBadgeText(for: match.startTime)
    }
}
