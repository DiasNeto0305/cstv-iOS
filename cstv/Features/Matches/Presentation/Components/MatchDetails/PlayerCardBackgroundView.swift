import SwiftUI

struct PlayerCardBackgroundView: View {
    let side: PlayerCardView.Side
    let usesFullCorners: Bool

    var body: some View {
        Group {
            if usesFullCorners {
                RoundedRectangle(cornerRadius: AppSpacing.large)
                    .fill(AppColors.cardBackground)
            } else {
                UnevenRoundedRectangle(cornerRadii: side.cornerRadii)
                    .fill(AppColors.cardBackground)
            }
        }
    }
}
