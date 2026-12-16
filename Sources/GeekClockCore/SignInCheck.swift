import Foundation

public enum SessionError: LocalizedError, Equatable, Sendable {
    case signedOut
    case failed(String)

    public var errorDescription: String? {
        switch self {
        case .signedOut: "Signed out"
        case .failed(let message): message
        }
    }
}

/// What to do after the usage request came back "signed out".
public enum SignedOutVerdict: Equatable, Sendable {
    /// claude.ai confirms there is no session.
    case signOut
    /// Still signed in, but the account's organization changed.
    case switchTo(orgID: String)
    /// Still signed in, or no way to tell: keep the session and ask again soon.
    case retry(reason: String)
}

/// One refused usage request is not proof of a sign-out: a claude.ai hiccup
/// looks the same. Decide by a fresh look at the account's organizations.
public func judgeSignedOutReply(_ organizations: Result<String, SessionError>, currentOrg: String) -> SignedOutVerdict {
    switch organizations {
    case .failure(.signedOut): .signOut
    case .failure(.failed(let message)): .retry(reason: message)
    case .success(let orgID) where orgID != currentOrg: .switchTo(orgID: orgID)
    case .success: .retry(reason: "claude.ai refused the usage request")
    }
}
