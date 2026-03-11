import SwiftUI

struct AppRootView: View {
    let appContainer: AppContainer

    var body: some View {
        MatchListView(
            viewModel: appContainer.makeMatchListViewModel(),
            makeDestination: { match in
                appContainer.makeMatchDetailsView(match: match)
            }
        )
    }
}
