import SwiftUI

struct MatchDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: MatchDetailsViewModel
    private let horizontalPadding = AppSpacing.medium

    init(viewModel: MatchDetailsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            AppColors.screenBackground
                .ignoresSafeArea()

            if let details = viewModel.state.details {
                content(details: details)
            } else if let errorMessage = viewModel.state.errorMessage {
                MatchesErrorView(message: errorMessage) {
                    Task {
                        await viewModel.retry()
                    }
                }
            } else {
                loadingView
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private func content(details: MatchDetails) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.mediumLarge) {
                MatchDetailsHeaderView(
                    title: details.league.name,
                    onBack: { dismiss() }
                )
                MatchDetailsSummaryView(details: details)
                    .padding(.top, AppSpacing.medium)
                MatchDetailsRosterView(details: details, horizontalPadding: horizontalPadding)
                Spacer(minLength: 0)
            }
            .padding(.top, AppSpacing.mediumSmall)
            .padding(.bottom, AppSpacing.extraLarge)
            .padding(.horizontal, horizontalPadding)
        }
    }

    private var loadingView: some View {
        VStack(spacing: AppSpacing.mediumLarge) {
            MatchDetailsHeaderView(
                title: viewModel.state.match.league.name,
                onBack: { dismiss() }
            )
            Spacer()
            ProgressView()
                .progressViewStyle(.circular)
                .tint(AppColors.primaryText)
                .scaleEffect(1.6)
                .frame(width: 44, height: 44)
            Spacer()
        }
        .padding(.top, AppSpacing.mediumSmall)
        .padding(.bottom, AppSpacing.extraLarge)
        .padding(.horizontal, horizontalPadding)
    }
}
