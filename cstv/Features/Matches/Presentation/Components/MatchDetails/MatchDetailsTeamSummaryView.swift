import SwiftUI

struct MatchDetailsTeamSummaryView: View {
    let team: TeamDetails

    var body: some View {
        VStack(spacing: 10) {
            MatchLogoView(imageURL: team.imageURL, size: 64)

            Text(team.name)
                .font(.appRoboto(size: 10))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .top)
        }
        .frame(width: 80)
    }
}
