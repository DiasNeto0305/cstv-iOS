import SwiftUI

struct MatchLeagueRowView: View {
    let league: LeagueSummary

    var body: some View {
        HStack(spacing: AppSpacing.small) {
            MatchLogoView(
                imageURL: league.imageURL,
                size: 16
            )

            Text(league.name)
                .font(.system(size: 8))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.medium)
        .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
    }
}
