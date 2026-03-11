import SwiftUI

struct MatchListContentView<Destination: View>: View {
    @State private var shouldShowScrollToTop = false
    private let scrollToTopThresholdIndex = 4
    private let maxMatchCardWidth: CGFloat = 620

    @ObservedObject var viewModel: MatchListViewModel
    let makeDestination: (MatchSummary) -> Destination

    var body: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .bottomTrailing) {
                AppColors.screenBackground
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: AppSpacing.large) {
                        Color.clear
                            .frame(height: 1)
                            .id("matchListTop")

                        MatchListHeaderView(title: viewModel.state.title)

                        LazyVStack(spacing: AppSpacing.large) {
                            ForEach(Array(viewModel.state.matches.enumerated()), id: \.element.id) { index, match in
                                if canOpenDetails(for: match) {
                                    NavigationLink {
                                        makeDestination(match)
                                    } label: {
                                        MatchCardView(match: match)
                                            .frame(maxWidth: maxMatchCardWidth)
                                            .frame(maxWidth: .infinity)
                                    }
                                    .buttonStyle(.plain)
                                    .onAppear {
                                        updateScrollToTopVisibility(for: index)
                                        Task {
                                            await viewModel.loadNextPageIfNeeded(currentItem: match)
                                        }
                                    }
                                } else {
                                    MatchCardView(match: match)
                                        .frame(maxWidth: maxMatchCardWidth)
                                        .frame(maxWidth: .infinity)
                                        .onAppear {
                                            updateScrollToTopVisibility(for: index)
                                            Task {
                                                await viewModel.loadNextPageIfNeeded(currentItem: match)
                                            }
                                        }
                                }
                            }

                            if viewModel.state.isLoadingNextPage {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(AppColors.primaryText)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, AppSpacing.large)
                            }
                        }
                    }
                    .padding(.top, AppSpacing.large)
                    .padding(.bottom, AppSpacing.extraLarge)
                    .screenPadding()
                }
                .refreshable {
                    await viewModel.refresh()
                }

                if shouldShowScrollToTop {
                    ScrollToTopButton {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            proxy.scrollTo("matchListTop", anchor: .top)
                        }
                    }
                    .padding(.trailing, AppSpacing.medium)
                    .padding(.bottom, AppSpacing.extraLarge)
                }
            }
        }
    }

    private func canOpenDetails(for match: MatchSummary) -> Bool {
        let undefinedTeamName = "A Definir"
        return match.homeTeam.name != undefinedTeamName &&
        match.awayTeam.name != undefinedTeamName
    }

    private func updateScrollToTopVisibility(for index: Int) {
        let shouldShow = index >= scrollToTopThresholdIndex

        guard shouldShow != shouldShowScrollToTop else {
            return
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            shouldShowScrollToTop = shouldShow
        }
    }
}
