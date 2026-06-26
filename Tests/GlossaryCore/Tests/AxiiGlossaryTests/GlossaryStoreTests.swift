import XCTest
@testable import AxiiGlossary

final class GlossaryStoreTests: XCTestCase {

    private var base: URL!

    override func setUpWithError() throws {
        base = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("axii-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(
            at: base.appendingPathComponent("glossaries"),
            withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: base)
    }

    private func store() -> GlossaryStore { GlossaryStore(baseDirectory: base) }

    private func writeActive(_ s: String) throws {
        try s.write(to: base.appendingPathComponent("active"), atomically: true, encoding: .utf8)
    }

    private func writeGlossary(_ name: String, _ json: String) throws {
        try json.write(to: base.appendingPathComponent("glossaries/\(name).json"),
                       atomically: true, encoding: .utf8)
    }

    func testLoadsActiveGlossary() throws {
        try writeActive("token-monitor")
        try writeGlossary("token-monitor", """
        { "terms": [ { "canonical": "enclave", "aliases": ["on game"] } ] }
        """)
        let g = store().loadActiveGlossary()
        XCTAssertEqual(g, Glossary(terms: [GlossaryTerm(canonical: "enclave", aliases: ["on game"])]))
    }

    func testActivePointerIsTrimmed() throws {
        try writeActive("  token-monitor \n")
        XCTAssertEqual(store().activeProject(), "token-monitor")
    }

    func testNoActivePointerReturnsEmpty() {
        XCTAssertNil(store().activeProject())
        XCTAssertEqual(store().loadActiveGlossary(), .empty)
    }

    func testBlankActivePointerReturnsEmpty() throws {
        try writeActive("   \n")
        XCTAssertNil(store().activeProject())
        XCTAssertEqual(store().loadActiveGlossary(), .empty)
    }

    func testMissingGlossaryFileReturnsEmpty() throws {
        try writeActive("does-not-exist")
        XCTAssertEqual(store().loadActiveGlossary(), .empty)
    }

    func testMalformedJSONReturnsEmpty() throws {
        try writeActive("broken")
        try writeGlossary("broken", "{ this is not valid json ")
        XCTAssertEqual(store().loadActiveGlossary(), .empty)
    }
}
