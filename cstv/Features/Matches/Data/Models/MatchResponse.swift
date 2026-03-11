import Foundation

struct MatchResponse: Decodable {
    let id: String
    let league: LeagueResponse?
    let serie: SerieResponse?
    let opponents: [MatchOpponentResponse]
    let status: String
    let beginAt: Date?

    nonisolated init(
        id: String,
        league: LeagueResponse?,
        serie: SerieResponse?,
        opponents: [MatchOpponentResponse],
        status: String,
        beginAt: Date?
    ) {
        self.id = id
        self.league = league
        self.serie = serie
        self.opponents = opponents
        self.status = status
        self.beginAt = beginAt
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case league
        case serie
        case opponents
        case status
        case beginAt = "begin_at"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIdentifier(forKey: .id)
        self.league = try container.decodeIfPresent(LeagueResponse.self, forKey: .league)
        self.serie = try container.decodeIfPresent(SerieResponse.self, forKey: .serie)
        self.opponents = try container.decodeIfPresent([MatchOpponentResponse].self, forKey: .opponents) ?? []
        self.status = try container.decode(String.self, forKey: .status)
        self.beginAt = try container.decodeIfPresent(Date.self, forKey: .beginAt)
    }
}

struct LeagueResponse: Decodable {
    let name: String?
    let imageURL: URL?

    private enum CodingKeys: String, CodingKey {
        case name
        case imageURL = "image_url"
    }

    nonisolated init(name: String?, imageURL: URL?) {
        self.name = name
        self.imageURL = imageURL
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.imageURL = try container.decodeURLIfPresent(forKey: .imageURL)
    }
}

struct SerieResponse: Decodable {
    let name: String?
    let fullName: String?

    private enum CodingKeys: String, CodingKey {
        case name
        case fullName = "full_name"
    }

    nonisolated init(name: String?, fullName: String?) {
        self.name = name
        self.fullName = fullName
    }
}

struct MatchOpponentResponse: Decodable {
    let opponent: OpponentResponse?

    nonisolated init(opponent: OpponentResponse?) {
        self.opponent = opponent
    }
}

struct OpponentResponse: Decodable {
    let id: String?
    let name: String?
    let imageURL: URL?

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case imageURL = "image_url"
    }

    nonisolated init(id: String?, name: String?, imageURL: URL?) {
        self.id = id
        self.name = name
        self.imageURL = imageURL
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try? container.decodeIdentifier(forKey: .id)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.imageURL = try container.decodeURLIfPresent(forKey: .imageURL)
    }
}
