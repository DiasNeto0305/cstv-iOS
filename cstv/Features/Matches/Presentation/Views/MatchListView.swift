import SwiftUI

struct MatchListView<Destination: View>: View {
    @StateObject private var viewModel: MatchListViewModel
    private let makeDestination: (MatchSummary) -> Destination

    init(
        viewModel: MatchListViewModel,
        makeDestination: @escaping (MatchSummary) -> Destination
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.makeDestination = makeDestination
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.state.isLoading && viewModel.state.matches.isEmpty {
                    MatchListLoadingView(title: viewModel.state.title)
                } else if let errorMessage = viewModel.state.errorMessage {
                    MatchesErrorView(message: errorMessage) {
                        Task {
                            await viewModel.retry()
                        }
                    }
                } else {
                    MatchListContentView(
                        viewModel: viewModel,
                        makeDestination: makeDestination
                    )
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .background(AppColors.screenBackground)
            .task {
                await viewModel.loadIfNeeded()
            }
        }
    }
}
