import Foundation

enum NetworkError: LocalizedError {
    case invalidResponse
    case requestFailed(statusCode: Int)
    case invalidRequest

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "A resposta do servidor é inválida."
        case .requestFailed(let statusCode):
            return "A requisição falhou com código de status \(statusCode)."
        case .invalidRequest:
            return "Não foi possível criar a requisição."
        }
    }
}
