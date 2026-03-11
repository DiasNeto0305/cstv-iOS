import SwiftUI

struct MatchDetailsHeaderView: View {
    let title: String
    let onBack: () -> Void

    var body: some View {
        ZStack {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(AppColors.primaryText)
                }

                Spacer()
            }

            Text(title)
                .font(.appRoboto(size: 18))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppSpacing.extraLarge)
        }
        .frame(height: AppSpacing.navigationBarHeight)
    }
}
