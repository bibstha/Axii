//
//  GlossaryStore.swift
//  Axii
//
//  File-backed access to the central glossary directory:
//
//      <base>/active                  one line: active project name (blank = off)
//      <base>/glossaries/<name>.json  one glossary per project
//
//  `base` defaults to ~/.config/axii. Every read is failure-tolerant: a
//  missing pointer, missing file, or malformed JSON yields an empty glossary
//  so the pipeline step becomes a silent no-op and never blocks dictation.
//

import Foundation

struct GlossaryStore {
    let baseDirectory: URL

    init(baseDirectory: URL = GlossaryStore.defaultBase()) {
        self.baseDirectory = baseDirectory
    }

    static func defaultBase() -> URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config", isDirectory: true)
            .appendingPathComponent("axii", isDirectory: true)
    }

    var activePointerURL: URL {
        baseDirectory.appendingPathComponent("active", isDirectory: false)
    }

    var glossariesDirectory: URL {
        baseDirectory.appendingPathComponent("glossaries", isDirectory: true)
    }

    func glossaryURL(for name: String) -> URL {
        glossariesDirectory.appendingPathComponent("\(name).json", isDirectory: false)
    }

    /// The active project name, or nil if the pointer is absent or blank.
    func activeProject() -> String? {
        guard let raw = try? String(contentsOf: activePointerURL, encoding: .utf8) else {
            return nil
        }
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    /// Load the glossary for the active project. Returns `.empty` on any
    /// failure (no active project, missing file, malformed JSON).
    func loadActiveGlossary() -> Glossary {
        guard let name = activeProject(),
              let data = try? Data(contentsOf: glossaryURL(for: name)),
              let glossary = try? JSONDecoder().decode(Glossary.self, from: data)
        else {
            return .empty
        }
        return glossary
    }
}
