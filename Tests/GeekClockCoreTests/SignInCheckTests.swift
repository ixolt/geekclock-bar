import Foundation
import Testing
@testable import GeekClockCore

private func isRetry(_ verdict: SignedOutVerdict) -> Bool {
    if case .retry = verdict { return true }
    return false
}

@Test func signsOutWhenTheAccountCheckAgrees() {
    #expect(judgeSignedOutReply(.failure(.signedOut), currentOrg: "org-1") == .signOut)
}

/// One refused usage request is not proof: the session still works.
@Test func staysSignedInWhenTheAccountIsStillThere() {
    #expect(isRetry(judgeSignedOutReply(.success("org-1"), currentOrg: "org-1")))
}

/// The user sees why, rather than a generic message.
@Test func keepsTheSessionWhenTheCheckItselfFails() {
    #expect(judgeSignedOutReply(.failure(.failed("HTTP 503")), currentOrg: "org-1") == .retry(reason: "HTTP 503"))
}

@Test func followsTheAccountToAnotherOrganization() {
    #expect(judgeSignedOutReply(.success("org-2"), currentOrg: "org-1") == .switchTo(orgID: "org-2"))
}
