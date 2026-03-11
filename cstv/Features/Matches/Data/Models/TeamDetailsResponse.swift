import Foundation

struct TeamDetailsResponse: Decodable {
    let id: String
    let name: String?
    let imageURL: URL?
    let players: [PlayerDetailsResponse]

    init(id: String, name: String?, imageURL: URL? = nil, players: [PlayerDetailsResponse] = []) {
        self.id = id
        self.name = name
        self.imageURL = imageURL
        self.players = players
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case imageURL = "image_url"
        case players
        case currentRoster = "current_roster"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIdentifier(forKey: .id)
        self.name = try container.decodeIfPresent(String.self, forKey: .name)
        self.imageURL = try container.decodeURLIfPresent(forKey: .imageURL)
        if let players = try container.decodeIfPresent(
            [PlayerDetailsResponse].self,
            forKey: .players
        ) {
            self.players = players
        } else if let currentRoster = try container.decodeIfPresent(
            [PlayerDetailsResponse].self,
            forKey: .currentRoster
        ) {
            self.players = currentRoster
        } else {
            self.players = []
        }
    }
}

struct PlayerDetailsResponse: Decodable {
    let id: String
    let nickname: String?
    let firstName: String?
    let lastName: String?
    let imageURL: URL?

    init(id: String, nickname: String? = nil, firstName: String? = nil, lastName: String? = nil, imageURL: URL? = nil) {
        self.id = id
        self.nickname = nickname
        self.firstName = firstName
        self.lastName = lastName
        self.imageURL = imageURL
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case nickname = "name"
        case firstName = "first_name"
        case lastName = "last_name"
        case imageURL = "image_url"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIdentifier(forKey: .id)
        self.nickname = try container.decodeIfPresent(String.self, forKey: .nickname)
        self.firstName = try container.decodeIfPresent(String.self, forKey: .firstName)
        self.lastName = try container.decodeIfPresent(String.self, forKey: .lastName)
        self.imageURL = try container.decodeURLIfPresent(forKey: .imageURL)
    }
}
