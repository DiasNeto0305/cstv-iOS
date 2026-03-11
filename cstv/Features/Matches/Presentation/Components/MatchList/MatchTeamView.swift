import SwiftUI

struct MatchTeamView: View {
    let team: TeamSummary
    
    private var displayName: String {
        team.name
    }

    var body: some View {
        VStack(spacing: 10) {
            MatchLogoView(imageURL: team.imageURL, size: 60)

            Text(displayName)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Time: \(displayName)")
    }
}
