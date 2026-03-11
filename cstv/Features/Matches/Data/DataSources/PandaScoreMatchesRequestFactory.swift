import Foundation

struct PandaScoreMatchesRequestFactory {
    private let appConfiguration: AppConfiguration

    init(appConfiguration: AppConfiguration) {
        self.appConfiguration = appConfiguration
    }

    func makeRequest(for scope: MatchFeedScope) throws -> URLRequest {
        try makeRequest(
            for: scope,
            page: 1,
            pageSize: scope.defaultPageSize
        )
    }
    
    func makeRequest(
        for scope: MatchFeedScope,
        page: Int,
        pageSize: Int
    ) throws -> URLRequest {
        var components = URLComponents(
            url: appConfiguration.pandaScoreBaseURL.appending(path: scope.path),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = scope.queryItems(
            page: page,
            pageSize: pageSize
        )

        guard let url = components?.url else {
            throw NetworkError.invalidRequest
        }

        return try makeAuthorizedRequest(url: url)
    }

    func makeMatchDetailsRequest(matchID: String) throws -> URLRequest {
        let url = appConfiguration.pandaScoreBaseURL.appending(path: "/matches/\(matchID)")
        return try makeAuthorizedRequest(url: url)
    }

    func makeTeamDetailsRequest(teamID: String) throws -> URLRequest {
        let url = appConfiguration.pandaScoreBaseURL.appending(path: "/teams/\(teamID)")
        return try makeAuthorizedRequest(url: url)
    }

    private func makeAuthorizedRequest(url: URL) throws -> URLRequest {
        guard let token = appConfiguration.pandaScoreToken else {
            throw AppConfigurationError.missingPandaScoreToken
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
        request.setValue("no-cache", forHTTPHeaderField: "Pragma")
        return request
    }
}

enum MatchFeedScope {
    case running
    case upcoming

    var path: String {
        switch self {
        case .running:
            return "/csgo/matches/running"
        case .upcoming:
            return "/csgo/matches/upcoming"
        }
    }
    
    var defaultPageSize: Int {
        switch self {
        case .running:
            return 10
        case .upcoming:
            return 20
        }
    }
    
    func queryItems(page: Int, pageSize: Int) -> [URLQueryItem] {
        var items = [
            URLQueryItem(name: "page[number]", value: String(page)),
            URLQueryItem(name: "page[size]", value: String(pageSize))
        ]

        switch self {
        case .running:
            break
        case .upcoming:
            items.append(URLQueryItem(name: "sort", value: "begin_at"))
        }

        return items
    }
}
