import Foundation
import OpenID4VCI
import Testing
@testable import EudiWalletKit

/// The stored authorization of a document keeps the credential identifiers
/// of its token response, so a later credential request can name them.
@Suite("Stored authorization keeps credential identifiers")
struct AuthorizedRequestDataTests {
    private let configuration = "test-pid-pid"

    private func authorized(identifiers: [String: [String]]?) throws -> AuthorizedRequest {
        let credentialIdentifiers: AuthorizationDetailsIdentifiers? = try identifiers.map { identifiers in
            try identifiers.reduce(into: AuthorizationDetailsIdentifiers()) { result, entry in
                result[try CredentialConfigurationIdentifier(value: entry.key)] = try entry.value.map { try CredentialIdentifier(value: $0) }
            }
        }
        return AuthorizedRequest(
            accessToken: try IssuanceAccessToken(accessToken: "access-token", tokenType: .init(value: "DPoP"), expiresIn: 600),
            refreshToken: try IssuanceRefreshToken(refreshToken: "refresh-token", expiresIn: 2_592_000),
            credentialIdentifiers: credentialIdentifiers,
            timeStamp: 1_000,
            dPopNonce: nil,
            grantType: .preAuthorizationCode
        )
    }

    private func identifiers(_ request: AuthorizedRequest) -> [String: [String]]? {
        request.credentialIdentifiers.map { identifiers in
            identifiers.reduce(into: [String: [String]]()) { $0[$1.key.value] = $1.value.map(\.value) }
        }
    }

    private func roundTrip(_ request: AuthorizedRequest) throws -> AuthorizedRequest {
        let stored = try JSONEncoder().encode(AuthorizedRequestData(from: request))
        return try JSONDecoder().decode(AuthorizedRequestData.self, from: stored).toAuthorizedRequest()
    }

    // K1
    @Test("Keeps the credential identifiers when stored and restored")
    func keepsIdentifiers() throws {
        let request = try authorized(identifiers: [configuration: ["identifier-1", "identifier-2"]])

        let restored = try roundTrip(request)

        #expect(identifiers(restored) == [configuration: ["identifier-1", "identifier-2"]])
        #expect(restored.accessToken.accessToken == "access-token")
        #expect(restored.refreshToken?.refreshToken == "refresh-token")
        #expect(restored.timeStamp == 1_000)
    }

    // K2
    @Test("Restores data stored before credential identifiers were kept")
    func restoresDataWithoutIdentifierField() throws {
        let stored = try JSONEncoder().encode(AuthorizedRequestData(from: authorized(identifiers: [configuration: ["identifier-1"]])))
        var json = try #require(try JSONSerialization.jsonObject(with: stored) as? [String: Any])
        #expect(json.removeValue(forKey: "credentialIdentifiers") != nil)
        let earlier = try JSONSerialization.data(withJSONObject: json)

        let restored = try JSONDecoder().decode(AuthorizedRequestData.self, from: earlier).toAuthorizedRequest()

        #expect(restored.credentialIdentifiers == nil)
        #expect(restored.accessToken.accessToken == "access-token")
        #expect(restored.refreshToken?.refreshToken == "refresh-token")
    }

    // K3
    @Test("Restores no credential identifiers when none were returned", arguments: [nil, [String: [String]]()])
    func keepsAbsentIdentifiersAbsent(identifiers: [String: [String]]?) throws {
        let restored = try roundTrip(authorized(identifiers: identifiers))

        #expect(restored.credentialIdentifiers == nil)
    }
}
