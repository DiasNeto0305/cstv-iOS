import Foundation
import SwiftUI

final class AppContainer {
    private let appConfiguration: AppConfiguration
    private let httpClient: HTTPClient

    init(
        appConfiguration: AppConfiguration = AppConfiguration(),
        httpClient: HTTPClient = URLSessionHTTPClient()
    ) {
        self.appConfiguration = appConfiguration
        self.httpClient = httpClient
    }

    private func makeMatchesRepository() -> MatchesRepository {
        let remoteDataSource = MatchesRemoteDataSourceImpl(
            httpClient: httpClient,
            appConfiguration: appConfiguration
        )
        return MatchesRepositoryImpl(remoteDataSource: remoteDataSource)
    }

    func makeMatchListViewModel() -> MatchListViewModel {
        let useCase = GetMatchesUseCase(repository: makeMatchesRepository())
        return MatchListViewModel(getMatchesUseCase: useCase)
    }

    func makeMatchDetailsView(match: MatchSummary) -> some View {
        let useCase = GetMatchDetailsUseCase(repository: makeMatchesRepository())
        let viewModel = MatchDetailsViewModel(match: match, getMatchDetailsUseCase: useCase)
        return MatchDetailsView(viewModel: viewModel)
    }
}
