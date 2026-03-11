import Foundation

extension JSONDecoder {
    static let pandaScore: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)

            if let date = ISO8601DateFormatter.pandaScoreWithFractionalSeconds.date(from: value) {
                return date
            }

            if let date = ISO8601DateFormatter.pandaScore.date(from: value) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid PandaScore date: \(value)"
            )
        }

        return decoder
    }()
}

private extension ISO8601DateFormatter {
    static let pandaScore: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    static let pandaScoreWithFractionalSeconds: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}
