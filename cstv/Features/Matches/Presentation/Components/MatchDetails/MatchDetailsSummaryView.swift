import SwiftUI

struct MatchDetailsSummaryView: View {
    let details: MatchDetails

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: AppSpacing.extraLarge) {
                MatchDetailsTeamSummaryView(team: details.homeTeam)

                Text("vs")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(AppColors.secondaryText)
                    .padding(.top, AppSpacing.large)

                MatchDetailsTeamSummaryView(team: details.awayTeam)
            }
            .frame(maxWidth: .infinity)

            Text(summaryDateText)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
        }
    }

    private var summaryDateText: String {
        if details.status == .inProgress {
            return "AGORA"
        }

        return MatchCardDateFormatter.makeBadgeText(for: details.startTime)
    }
}
