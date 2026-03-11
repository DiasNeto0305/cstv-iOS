import XCTest
@testable import cstv

@MainActor
final class AppConfigurationTests: XCTestCase {
    func testPandaScoreTokenUsesEnvironmentValueWhenProvided() {
        let configuration = AppConfiguration(
            bundle: Bundle(for: Self.self),
            environment: ["PANDASCORE_API_TOKEN": " test-token "]
        )

        XCTAssertEqual(configuration.pandaScoreToken, "test-token")
    }

    func testPandaScoreBaseURLUsesEnvironmentValueWhenProvided() {
        let configuration = AppConfiguration(
            bundle: Bundle(for: Self.self),
            environment: ["PANDASCORE_BASE_URL": " https://example.com/api "]
        )

        XCTAssertEqual(configuration.pandaScoreBaseURL, URL(string: "https://example.com/api"))
    }

    func testPandaScoreBaseURLFallsBackToDefaultValue() {
        let configuration = AppConfiguration(
            bundle: Bundle(for: Self.self),
            environment: [:]
        )

        XCTAssertEqual(configuration.pandaScoreBaseURL, URL(string: "https://api.pandascore.co"))
    }
}
