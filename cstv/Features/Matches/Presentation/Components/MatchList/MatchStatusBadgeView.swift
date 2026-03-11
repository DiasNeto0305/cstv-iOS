import SwiftUI

struct MatchStatusBadgeView: View {
    let title: String
    let isLive: Bool

    var body: some View {
        Text(title)
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, AppSpacing.small)
            .padding(.vertical, 6)
            .background(backgroundColor)
            .clipShape(.rect(
                topLeadingRadius: 0,
                bottomLeadingRadius: AppSpacing.medium,
                bottomTrailingRadius: 0,
                topTrailingRadius: 0
            ))
    }

    private var backgroundColor: Color { isLive ? AppColors.liveBadge : AppColors.badgeBackground }
}
