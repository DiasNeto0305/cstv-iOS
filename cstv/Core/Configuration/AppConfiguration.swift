import Foundation

struct AppConfiguration {
    private let bundle: Bundle
    private let environment: [String: String]

    init(
        bundle: Bundle = .main,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) {
        self.bundle = bundle
        self.environment = environment
    }

    var pandaScoreBaseURL: URL {
        if let customValue = environmentValue(forKey: "PANDASCORE_BASE_URL"),
           let url = URL(string: customValue) {
            return url
        }

        if let customValue = stringValue(forInfoKey: "PANDASCORE_BASE_URL"),
           let url = URL(string: customValue) {
            return url
        }

        return URL(string: "https://api.pandascore.co")!
    }

    var pandaScoreToken: String? {
        environmentValue(forKey: "PANDASCORE_API_TOKEN")
            ?? stringValue(forInfoKey: "PANDASCORE_API_TOKEN")
    }

    private func environmentValue(forKey key: String) -> String? {
        sanitized(environment[key])
    }

    private func stringValue(forInfoKey key: String) -> String? {
        let infoValue = bundle.object(forInfoDictionaryKey: key) as? String
        return sanitized(infoValue)
    }

    private func sanitized(_ value: String?) -> String? {
        guard let trimmedValue = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmedValue.isEmpty else {
            return nil
        }

        return trimmedValue
    }
}

enum AppConfigurationError: LocalizedError {
    case missingPandaScoreToken

    var errorDescription: String? {
        switch self {
        case .missingPandaScoreToken:
            return "Nao foi possivel carregar as partidas agora. Tente novamente."
        }
    }
}
