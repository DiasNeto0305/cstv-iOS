import SwiftUI

struct MatchListLoadingView: View {
    let title: String

    var body: some View {
        ZStack {
            AppColors.screenBackground
                .ignoresSafeArea()

            VStack {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(AppColors.primaryText)
                    .scaleEffect(1.6)
                    .frame(width: 44, height: 44)
                    .accessibilityLabel("Carregando partidas")
            }

            VStack(alignment: .leading) {
                MatchListHeaderView(title: title)
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, AppSpacing.large)
            .padding(.bottom, AppSpacing.extraLarge)
            .screenPadding()
        }
    }
}
