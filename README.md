# Imperialism II SGEditor — native macOS

A native SwiftUI/AppKit save-game editor for *Imperialism II: Age of Exploration*, targeting macOS 15 or later.

## Features

- Open and save `.imp` games. Edits are applied to the original byte stream, so unrecognized sections and bytes remain unchanged.
- Inspect and edit all 40 map-field bytes, visual terrain, production, and owner.
- Assign an owner to one field or an entire province; edit province owner, fort level, expanded state, and every raw province byte.
- Reveal or hide map visibility per Great Power or for everybody, and reveal resources per player or for everybody.
- Navigate the 108 × 60 world map, zoom from 20% to 400%, and view its terrain/resource artwork and building markers.
- Invalid headers, malformed country tables, missing map data, and truncated province records are rejected with an error instead of indexing beyond the file.

The fork's existing terrain rules and fixes are retained, including the terrain selection/resource synchronization, terrain and coastline transition updates, grain connections, desert/tundra distinctions, exclusion of plain Swamp from selectable terrain, and building overlays. See [CHANGELOG.md](CHANGELOG.md), [TILE_STRUCTURE.md](TILE_STRUCTURE.md), and [PROVINCE_STRUCTURE.md](PROVINCE_STRUCTURE.md).

## Build and run

Requires Xcode 16 or newer and macOS 15 SDK. From the repository root:

```sh
swift test
swift run Imperialism2SGEditor
```

To build a launchable `.app` bundle:

```sh
./scripts/build-app.sh
open ".build/Imperialism II SGEditor.app"
```

The bundle is unsigned and intended for local use. Open a save with **Open Save…**, edit it, and use **Save Changes** (⌘S) to write back to the same file. The editor does not modify a file while opening it.

## Tests and known limits

`swift test` creates synthetic save files to cover metadata/map/province parsing, preservation of unknown bytes during edits, invalid headers, and truncated data. It also ports the fork's terrain-transition regressions: 216 selectable-terrain/direction/parity cases and 12 mixed-terrain cases. No real `.imp` fixture is checked into this repository, so the parser has not been validated against a local campaign save in this port. In-game visual/save-reload verification remains necessary, especially for coastal transition bytes whose encoding is still provisional (see [TODO.md](TODO.md)).

The parser follows the documented save layout: a country table at byte 6838, a 6480-record map of 40 bytes per field, and variable-length province records terminated by `FF FF`. It validates bounds and record lengths before exposing a file for editing. Raw-byte editing intentionally allows changing structural bytes; malformed results from deliberate raw edits can be safely rejected on a later open.

## Acknowledgments

- **Reken41** — original Imperialism II Save Game Editor.
- **jjalexander** — resource-reveal fixes and improvements.
- **ephbuck** — fork enhancements and reverse-engineered references retained in this port.
