import XCTest
@testable import BrisaCore

/// The byte-level fast paths must answer exactly like the Unicode-aware implementations they front.
final class PathFastPathTests: XCTestCase {
    private func referenceWithin(_ path: String, _ parent: String) -> Bool {
        if parent == "/" { return path.hasPrefix("/") }
        return path == parent || path.hasPrefix(parent + "/")
    }

    func testWithinMatchesUnicodeAwareReference() {
        let nfc = "/Users/a/caf\u{E9}"
        let nfd = "/Users/a/cafe\u{301}"
        let corpus = [
            "", "/", "/Users", "/Users/a", "/Users/a/", "/Users/a/Library", "/Users/a/Library/Caches",
            "/Users/a/Library/Cachesx", "/Users/a/Library/Caches/x", "/Users/ab", "/Users/a b/c", "relative/a",
            nfc, nfd, nfc + "/x", nfd + "/x", nfc + "x", nfd + "x",
            "/Users/a/cafe", "/Users/a/cafe/\u{301}x", "/Users/a/\u{301}", "/Users/a/\u{301}/x",
            "/Users/a/日本語", "/Users/a/日本語/x", "/Users/a/日本", "/USERS/A", "/Users/a//x"
        ]
        for path in corpus {
            for parent in corpus {
                XCTAssertEqual(
                    SafetyPolicy.within(path, parent),
                    referenceWithin(path, parent),
                    "within(\(path.debugDescription), \(parent.debugDescription))"
                )
            }
        }
    }

    func testSensitiveComponentsStayDeniedAndOrdinaryPathsStayAllowed() {
        let home = "/Users/fastpath"
        let policy = ReadAuthorizationPolicy(home: home, avoidInteractiveTCCPrompts: false)
        let denied: [(String, ReadDecision)] = [
            ("/Library/Caches/app/.ssh/known", .deniedSensitive("sensitive_component:.ssh")),
            ("/Library/Caches/app/Keychains", .deniedSensitive("sensitive_component:keychains")),
            ("/Library/Caches/app/.ENV.local", .deniedSensitive("sensitive_file:.env.local")),
            ("/Library/Caches/app/Server.PEM", .deniedSensitive("sensitive_file:server.pem")),
            ("/Library/Caches/app/private.key", .deniedSensitive("sensitive_file:private.key")),
            ("/Library/Caches/app/id_ed25519.pub", .deniedSensitive("credential_file:id_ed25519.pub")),
            ("/Library/Caches/app/auth.json", .deniedSensitive("credential_file:auth.json")),
            ("/Library/Caches/app/MyCredentialStore/x", .deniedSensitive("secret_name:mycredentialstore")),
            ("/Library/Caches/app/top-secrets", .deniedSensitive("secret_name:top-secrets")),
            ("/Library/Caches/app/Cookies", .deniedSensitive("secret_name:cookies")),
            ("/.claude-work/projects/demo/memory", .deniedSensitive("claude_memory")),
            ("/.claude/projects/demo/memory/note.md", .deniedSensitive("claude_memory")),
            ("/Library/Caches/dev.brisa.build/Brisa.app", .deniedSensitive("brisa_internal")),
            ("/Library/Caches/BrisaBuild.abc123/x", .deniedSensitive("brisa_internal"))
        ]
        for (suffix, expected) in denied {
            XCTAssertEqual(policy.evaluate(home + suffix, checkSymlinks: false), expected, suffix)
        }
        // A sensitive component later in the path outranks the Brisa-internal marker, as before.
        XCTAssertEqual(
            policy.evaluate(home + "/Library/Caches/dev.brisa.ipc/.ssh", checkSymlinks: false),
            .deniedSensitive("sensitive_component:.ssh")
        )
        let allowed = [
            "/Library/Caches/com.example/data.bin",
            "/Library/Caches/app/environment",
            "/Library/Caches/app/keychain-helper",
            "/Library/Caches/app/monkey",
            "/Library/Caches/app/projects/demo/memory",
            "/Library/Caches/app/cookies.sqlite",
            "/Library/Caches/café/日本語.cache"
        ]
        for suffix in allowed {
            XCTAssertEqual(policy.evaluate(home + suffix, checkSymlinks: false), .allowed, suffix)
        }
    }

    func testMeasurementSkipsNeverTouchedChildrenAndRoots() throws {
        let f = try Fixture()
        let root = f.home.appendingPathComponent("Library/Caches/com.example.fast", isDirectory: true)
        let keep = root.appendingPathComponent("keep", isDirectory: true)
        let open = root.appendingPathComponent("open", isDirectory: true)
        try FileManager.default.createDirectory(at: keep, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: open, withIntermediateDirectories: true)
        try Data(repeating: 1, count: 8192).write(to: keep.appendingPathComponent("a.bin"))
        try Data(repeating: 1, count: 4096).write(to: open.appendingPathComponent("b.bin"))
        let policy = ReadAuthorizationPolicy(home: f.home.path, avoidInteractiveTCCPrompts: false)

        func measure(neverTouched: Set<String>) -> MeasurementResult? {
            var seen = Set<InodeKey>()
            var examined = 0
            return StorageMeasurement.measure(
                path: root.path, category: .appCaches, readPolicy: policy, claimedPaths: [],
                neverTouchedPaths: neverTouched, seenInodes: &seen, cancellation: CancellationFlag(),
                examinedCounter: &examined
            )
        }

        XCTAssertEqual(measure(neverTouched: [])?.childCount, 2)
        XCTAssertEqual(measure(neverTouched: [keep.path])?.childCount, 1)
        XCTAssertEqual(measure(neverTouched: [keep.path])?.logicalBytes, 4096)
        XCTAssertNil(measure(neverTouched: [root.path]))
        XCTAssertNil(measure(neverTouched: [root.deletingLastPathComponent().path]))
    }
}
