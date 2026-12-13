# Running TODO

Keep unresolved findings here as work progresses. Mark completed items and add the
verification used when closing them.

## Terrain rendering and save compatibility

- [ ] Investigate coastal blending before treating shoreline edits as verified.
  Saved bytes 11–13 contain values the current transition routine does not fully
  reproduce. Confirm their encoding and interaction with province borders, rivers,
  and shoreline variants before changing the algorithm.
- [ ] Verify edited terrain visually in-game after saving and reloading. Cover
  farmland clusters, forests, swamps, desert/tundra boundaries, hills/mountains,
  and coastlines. Synthetic tests do not verify game rendering.
- [ ] Confirm visual type 14's identity and default profile. The editor labels it
  `Swamp (Tin)` and assigns swamp terrain/tin production, while reference saves
  also contain type 14 with terrain category 0 and no resource. Establish the
  game's actual rule before changing this behavior.
- [ ] Investigate existing connection-mask inconsistencies in `slot0.imp` and
  `slot2.imp`, and the special type-14 cases. Determine whether they reflect prior
  edits, game behavior, or an incomplete rule. Any future repair operation should
  preview its changes and preserve the original save.
- [ ] Verify neighbor behavior at the first/last map columns and polar rows against
  the game, including whether east/west connections wrap.
- [ ] Reconcile transition-byte names and descriptions in code, raw-grid headers,
  and `TILE_STRUCTURE.md` as their meanings are verified. Byte 14's description
  has been corrected; other transition descriptions remain provisional.

## Native macOS port

- [ ] Validate opening, editing, saving, and reopening a real campaign `.imp` file.
  The repository contains no real save fixture; current tests use synthetic files.
- [x] Build the SwiftPM application bundle and verify its plist, executable,
  and packaged map artwork on macOS 15.8.3 (2026-12-13). Manual window and
  in-game visual verification remains outstanding.
- [ ] Add further parser fixtures from lawfully available saves if they can be
  shared without exposing private game data.
