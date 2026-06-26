import XCTest
@testable import AxiiGlossary

final class GlossaryReplacerTests: XCTestCase {

    private func glossary(_ pairs: [(String, [String])]) -> Glossary {
        Glossary(terms: pairs.map { GlossaryTerm(canonical: $0.0, aliases: $0.1) })
    }

    func testSingleWordReplacement() {
        let g = glossary([("enclave", ["enclay"])])
        XCTAssertEqual(GlossaryReplacer.apply("the enclay is open", glossary: g),
                       "the enclave is open")
    }

    func testMultiWordPhraseReplacement() {
        let g = glossary([("enclave", ["on game"])])
        XCTAssertEqual(GlossaryReplacer.apply("deploy the on game now", glossary: g),
                       "deploy the enclave now")
    }

    func testCaseInsensitiveMatchPreservesCanonical() {
        let g = glossary([("Parakeet", ["para keet"])])
        XCTAssertEqual(GlossaryReplacer.apply("the Para Keet model", glossary: g),
                       "the Parakeet model")
    }

    func testWordBoundaryDoesNotCorruptSubstrings() {
        // "cat" must not be replaced inside "category" or "scatter".
        let g = glossary([("dog", ["cat"])])
        XCTAssertEqual(GlossaryReplacer.apply("the category of scatter", glossary: g),
                       "the category of scatter")
        XCTAssertEqual(GlossaryReplacer.apply("a cat sat", glossary: g),
                       "a dog sat")
    }

    func testLongestAliasWinsOnOverlap() {
        // "on game over" should map to the longer alias, not partially to "on game".
        let g = glossary([
            ("checkpoint", ["on game over"]),
            ("enclave", ["on game"]),
        ])
        XCTAssertEqual(GlossaryReplacer.apply("reached on game over today", glossary: g),
                       "reached checkpoint today")
    }

    func testMultipleOccurrences() {
        let g = glossary([("enclave", ["on game"])])
        XCTAssertEqual(GlossaryReplacer.apply("on game and on game", glossary: g),
                       "enclave and enclave")
    }

    func testEmptyGlossaryIsPassthrough() {
        XCTAssertEqual(GlossaryReplacer.apply("untouched text", glossary: .empty),
                       "untouched text")
    }

    func testSpecialRegexCharactersInAliasAndCanonical() {
        // Alias and canonical may contain regex-significant characters.
        let g = glossary([("C++", ["see plus plus"])])
        XCTAssertEqual(GlossaryReplacer.apply("I write see plus plus daily", glossary: g),
                       "I write C++ daily")
    }
}
