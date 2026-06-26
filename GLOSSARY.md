# Project glossaries (offline term correction)

Axii's ASR model is generic and mistranscribes domain jargon — e.g. "enclave"
comes out as "on game". This fork adds a deterministic, **offline** find-and-replace
step that rewrites known mistranscriptions to the correct term, scoped to whichever
project you're currently working on.

No cloud, no LLM, no network — it's a local string replacement applied to the
transcription before it's pasted.

## How it works

1. A `Glossary` processing step is part of the **Dictation** mode pipeline.
2. On each dictation it reads `~/.config/axii/active` to find the active project,
   loads `~/.config/axii/glossaries/<project>.json`, and rewrites any alias it
   finds in the text to that term's canonical form.
3. If there's no active project, or the file is missing/malformed, the step is a
   silent no-op — dictation is never blocked.

Matching is case-insensitive, phrase-aware (multi-word aliases like "on game"),
anchored to word boundaries (won't corrupt substrings), and applies the longest
alias first.

## Layout

```
~/.config/axii/
├── active                      # one line: active project name (blank = off)
└── glossaries/
    └── token-monitor.json
```

Glossary file format — list the **correct** term and its known mistranscriptions:

```json
{
  "terms": [
    { "canonical": "enclave",  "aliases": ["on game", "in clave", "enclay"] },
    { "canonical": "Parakeet", "aliases": ["pair a keet", "para keet"] }
  ]
}
```

When dictation produces a new wrong spelling for a term, just add it to that term's
`aliases` — no rebuild needed.

## CLI: `axii-glossary`

`Scripts/axii-glossary` manages the active project and word lists:

```bash
axii-glossary use token-monitor    # set the active glossary
axii-glossary none                 # turn correction off
axii-glossary list                 # list glossaries (* = active)
axii-glossary edit token-monitor   # open the json in $EDITOR (creates a skeleton)
axii-glossary status               # show the active project
```

Put it on your PATH, e.g.:

```bash
ln -s "$PWD/Scripts/axii-glossary" /usr/local/bin/axii-glossary
```

The directory can be overridden with `AXII_GLOSSARY_DIR` (used by the CLI; the
app's step uses `~/.config/axii` unless its `directory` config is set).

## Tests

The pure correction core has a standalone test package:

```bash
cd Tests/GlossaryCore && swift test
```

(If `swift test` reports `no such module 'XCTest'`, you're on Command Line Tools —
prefix with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.)
