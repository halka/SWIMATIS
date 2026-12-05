import Foundation

enum ATISRequestError: LocalizedError {
    case invalidRequest
    case invalidResponse
    case invalidPayload(String)
    case authenticationFailed
    case authenticationSessionMissing
    case authenticationExpired
    case httpStatus(Int)
    case service(code: String, description: String)

    var errorDescription: String? {
        switch self {
        case .invalidRequest:
            String(localized: "error.request.invalid")
        case .invalidResponse:
            String(localized: "error.response.invalid")
        case .invalidPayload(let detail):
            String(format: String(localized: "error.response.invalidPayload"), detail)
        case .authenticationFailed:
            String(localized: "error.swim.loginFailed")
        case .authenticationSessionMissing:
            String(localized: "error.swim.sessionMissing")
        case .authenticationExpired:
            String(localized: "error.swim.sessionExpired")
        case .httpStatus(let status):
            String(format: String(localized: "error.http.status"), status)
        case .service(let code, let description):
            serviceMessage(code: code, description: description)
        }
    }

    private func serviceMessage(code: String, description: String) -> String {
        switch code {
        case "2":
            return String(localized: "error.swim.airportRequired")
        case "3":
            return String(localized: "error.swim.countRequired")
        case "4":
            return String(format: String(localized: "error.swim.airportUnknown"), description)
        case "5":
            return String(localized: "error.swim.airportLimitExceeded")
        case "6":
            return String(format: String(localized: "error.swim.countInvalid"), description)
        case "99":
            return String(localized: "error.swim.unexpected")
        default:
            return String(format: String(localized: "error.swim.service"), code, description)
        }
    }
}
