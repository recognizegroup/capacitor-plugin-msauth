import XCTest
import Capacitor
@testable import Plugin

class PluginTests: XCTestCase {

    private struct CallOutcome {
        var resolved: [CAPPluginCallResult] = []
        var rejected: [CAPPluginCallError] = []
    }

    /// Runs a plugin method with the given options and records every resolve/reject it produces.
    private func invoke(_ method: (MsAuthPlugin) -> (CAPPluginCall) -> Void, options: [String: Any]) -> CallOutcome {
        var outcome = CallOutcome()
        let call = CAPPluginCall(
            callbackId: "test",
            methodName: "test",
            options: options,
            success: { result, _ in outcome.resolved.append(result!) },
            error: { error in outcome.rejected.append(error!) }
        )!
        method(MsAuthPlugin())(call)
        return outcome
    }

    private let methods: [(String, (MsAuthPlugin) -> (CAPPluginCall) -> Void)] = [
        ("login", MsAuthPlugin.login),
        ("logout", MsAuthPlugin.logout),
        ("logoutAll", MsAuthPlugin.logoutAll)
    ]

    func testMissingClientIdRejectsOnce() {
        for (name, method) in methods {
            let outcome = invoke(method, options: [:])
            XCTAssertEqual(outcome.rejected.map(\.message), ["Invalid client ID specified."], name)
            XCTAssertTrue(outcome.resolved.isEmpty, name)
        }
    }

    func testInvalidAuthorityTypeRejectsOnce() {
        for (name, method) in methods {
            let outcome = invoke(method, options: ["clientId": "00000000-0000-0000-0000-000000000000", "authorityType": "OIDC"])
            XCTAssertEqual(outcome.rejected.map(\.message), ["authorityType must be one of 'AAD' or 'B2C' or 'CIAM'"], name)
            XCTAssertTrue(outcome.resolved.isEmpty, name)
        }
    }

    func testAuthorityTypeRawValues() {
        XCTAssertEqual(AuthorityType(rawValue: "aad"), .aad)
        XCTAssertEqual(AuthorityType(rawValue: "b2c"), .b2c)
        XCTAssertEqual(AuthorityType(rawValue: "ciam"), .ciam)
        XCTAssertNil(AuthorityType(rawValue: "AAD"))
    }

    func testCheckAppOpenIgnoresNonMsalUrls() {
        XCTAssertFalse(MsAuthPlugin.checkAppOpen(url: URL(string: "https://example.com/callback")!))
    }
}
