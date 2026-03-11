import Foundation

enum MatchStatus: String, Equatable, Sendable {
    case ended
    case inProgress
    case scheduled

    var priority: Int {
        switch self {
        case .inProgress:
            return 0
        case .scheduled:
            return 1
        case .ended:
            return 2
        }
    }

    var title: String {
        switch self {
        case .ended:
            return "Finalizado"
        case .inProgress:
            return "Em Andamento"
        case .scheduled:
            return "Agendado"
        }
    }
}
