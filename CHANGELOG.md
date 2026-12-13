# Changelog

## 2026-11-14

- Added zoomable building overlays for towns, capitals, forts, and ports, with
  building-name tooltips and live refresh after tile edits. Unknown building codes
  receive a generic building marker. WPF binding checks cover 12 building codes
  and prevent fort-level bytes alone from marking empty tiles as buildings.
- Fixed the Production dropdown remaining on the previous selection when changing
  a tile's visual type assigns a new default resource.
- Removed the non-tin Swamp option from the visual dropdown. Existing plain swamp
  tiles retain their rendering definition.
- Fixed grain and other flat-terrain connection masks, updating the edited tile and
  its neighbors when matching terrain is added or removed.
- Corrected desert/tundra matching: desert matches desert, while tundra and furry
  tundra can connect to each other.
- Updated the byte-14 reference and added PowerShell regression checks for all
  18 selectable tile options, mixed terrain, and reference-save grain connections.
- Rebuilt the local Debug executable. Build outputs and the local game installation
  remain excluded from version control.

Validation: Debug build succeeded with existing framework warnings; 216 terrain
cases and 12 mixed-terrain cases passed. Grain checks matched all 167 grain tiles
in the reference `slot3.imp` save. In-game visual validation and coastal blending
remain open; see [the running TODO list](TODO.md).

## 2026-12-13 — Native macOS port

- Replaced the Windows/WPF application with a native SwiftUI/AppKit application and Swift Package Manager build.
- Ported safe `.imp` parsing and in-place map/province record editing; unmodified file sections and unknown bytes are retained when saving.
- Added map, owner, terrain, production, raw-byte, province owner/fort/expansion, map reveal/hide, resource reveal, zoom, and artwork interfaces.
- Added synthetic parser/save-preservation tests and native build/run documentation.
- Removed the Windows-only application project and PowerShell harnesses.

Validation: `swift test` passed 6 focused tests with Xcode 16.0 / Swift 6.0, including 216 selectable-terrain/direction/parity cases and 12 mixed-terrain cases. The native `.app` bundle built and its plist, executable, and artwork were checked. Real-save and in-game validation remains open because no `.imp` fixture is checked in.
