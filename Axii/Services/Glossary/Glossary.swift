//
//  Glossary.swift
//  Axii
//
//  Pure, dependency-free model and replacement core for project glossaries.
//  No macOS-only imports so the logic can be unit-tested directly with SPM.
//
//  A glossary maps each correct domain term (`canonical`) to a list of known
//  mistranscriptions (`aliases`). The replacer rewrites any alias found in the
//  text back to its canonical form.
//

import Foundation

struct GlossaryTerm: Codable, Equatable {
    let canonical: String
    let aliases: [String]
}

struct Glossary: Codable, Equatable {
    let terms: [GlossaryTerm]

    static let empty = Glossary(terms: [])
}

enum GlossaryReplacer {
    /// Rewrite every alias occurrence in `text` to its canonical term.
    ///
    /// Matching is case-insensitive, phrase-aware (multi-word aliases),
    /// anchored to word boundaries (never corrupts substrings inside larger
    /// words), and applied longest-alias-first to avoid partial-overlap
    /// conflicts. The canonical term is written verbatim.
    static func apply(_ text: String, glossary: Glossary) -> String {
        // Flatten to (alias, canonical) pairs, dropping empty aliases.
        var pairs: [(alias: String, canonical: String)] = []
        for term in glossary.terms {
            for alias in term.aliases where !alias.isEmpty {
                pairs.append((alias, term.canonical))
            }
        }
        guard !pairs.isEmpty else { return text }

        // Longest alias first so an overlapping shorter alias can't claim a
        // prefix of a longer one (e.g. "on game" inside "on game over").
        pairs.sort { $0.alias.count > $1.alias.count }

        var result = text
        for pair in pairs {
            let pattern = "\\b" + NSRegularExpression.escapedPattern(for: pair.alias) + "\\b"
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
                continue
            }
            let template = NSRegularExpression.escapedTemplate(for: pair.canonical)
            let range = NSRange(result.startIndex..., in: result)
            result = regex.stringByReplacingMatches(in: result, options: [], range: range, withTemplate: template)
        }
        return result
    }
}
