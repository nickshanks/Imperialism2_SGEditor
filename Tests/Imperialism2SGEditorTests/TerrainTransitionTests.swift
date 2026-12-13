import XCTest

@testable import Imperialism2SGEditor

@MainActor
final class TerrainTransitionTests: XCTestCase {
  func testSelectableTerrainConnectionsForEachDirectionAndRowParity() {
    let blank = oceanTile()
    for terrain in GameData.terrains {
      for centerIndex in [218, 326] {
        for direction in 0..<6 {
          var tiles = Array(repeating: blank, count: GameData.tileCount)
          let neighborIndex = EditorModel.neighborIndex(centerIndex, direction: direction)
          tiles[centerIndex] = TileRecord(index: centerIndex, bytes: blank.bytes)
          tiles[neighborIndex] = TileRecord(index: neighborIndex, bytes: blank.bytes)
          EditorModel.updateTerrainAndTransitions(
            tileIndex: centerIndex, graphic: terrain.id, tiles: &tiles)
          EditorModel.updateTerrainAndTransitions(
            tileIndex: neighborIndex, graphic: terrain.id, tiles: &tiles)

          let connectionBit = UInt8(1 << ((direction + 5) % 6))
          let neighborBit = UInt8(1 << ((direction + 2) % 6))
          let isSea = terrain.id == 0
          XCTAssertEqual(
            tiles[centerIndex].bytes[14], isSea ? 0 : connectionBit,
            "\(terrain.name), direction \(direction), row parity \(centerIndex)")
          XCTAssertEqual(
            tiles[neighborIndex].bytes[14], isSea ? 0 : neighborBit,
            "\(terrain.name), neighbor direction \(direction), row parity \(centerIndex)")

          let replacement: UInt8 = isSea ? 1 : 0
          EditorModel.updateTerrainAndTransitions(
            tileIndex: neighborIndex, graphic: replacement, tiles: &tiles)
          XCTAssertEqual(tiles[centerIndex].bytes[14], 0, "Connection removal for \(terrain.name)")
          if isSea {
            XCTAssertEqual(tiles[centerIndex].bytes[15], connectionBit, "Sea-to-land edge")
          }
        }
      }
    }
  }

  func testMixedTerrainConnectionRulesRetainForkFixes() {
    let connectedPairs: [(UInt8, UInt8, Int)] = [
      (7, 8, 14), (8, 7, 14), (12, 18, 14), (18, 12, 14), (7, 9, 15), (9, 7, 15),
    ]
    for (center, neighbor, byteOffset) in connectedPairs {
      var tiles = makeWorld(center: center, neighbor: neighbor)
      EditorModel.updateTerrainAndTransitions(tileIndex: 218, graphic: center, tiles: &tiles)
      EditorModel.updateTerrainAndTransitions(tileIndex: 219, graphic: neighbor, tiles: &tiles)
      XCTAssertEqual(
        tiles[218].bytes[byteOffset], 2,
        "Expected connection for visual types \(center)/\(neighbor)")
    }

    let separatePairs: [(UInt8, UInt8)] = [
      (11, 12), (12, 11), (11, 18), (18, 11), (5, 16), (13, 15),
    ]
    for (center, neighbor) in separatePairs {
      var tiles = makeWorld(center: center, neighbor: neighbor)
      EditorModel.updateTerrainAndTransitions(tileIndex: 218, graphic: center, tiles: &tiles)
      EditorModel.updateTerrainAndTransitions(tileIndex: 219, graphic: neighbor, tiles: &tiles)
      XCTAssertEqual(
        tiles[218].bytes[14], 0, "Unexpected connection for visual types \(center)/\(neighbor)")
    }
  }

  private func makeWorld(center: UInt8, neighbor: UInt8) -> [TileRecord] {
    let blank = oceanTile()
    var tiles = Array(repeating: blank, count: GameData.tileCount)
    tiles[218] = TileRecord(index: 218, bytes: blank.bytes)
    tiles[219] = TileRecord(index: 219, bytes: blank.bytes)
    EditorModel.updateTerrainAndTransitions(tileIndex: 218, graphic: center, tiles: &tiles)
    EditorModel.updateTerrainAndTransitions(tileIndex: 219, graphic: neighbor, tiles: &tiles)
    return tiles
  }

  private func oceanTile() -> TileRecord {
    var bytes = [UInt8](repeating: 0, count: GameData.tileSize)
    bytes[1] = 5
    bytes[21] = 255
    bytes[22] = 0
    bytes[23] = 255
    bytes[24] = 255
    return TileRecord(index: 0, bytes: bytes)
  }
}
