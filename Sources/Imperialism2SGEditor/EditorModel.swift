import AppKit
import Combine
import Foundation
import UniformTypeIdentifiers

@MainActor
final class EditorModel: ObservableObject {
  @Published private(set) var saveGame: SaveGame?
  @Published var selectedTileIndex: Int?
  @Published var selectedCityIndex: Int?
  @Published var status = "Open an Imperialism II saved game to begin."
  @Published var zoom = 1.0
  @Published var chosenOwner: UInt8 = 0
  @Published var autoAssignOwner = false
  @Published var assignProvince = false

  private(set) var fileURL: URL?

  var selectedTile: TileRecord? {
    guard let index = selectedTileIndex, let game = saveGame, game.tiles.indices.contains(index)
    else { return nil }
    return game.tiles[index]
  }

  var selectedCity: CityRecord? {
    guard let index = selectedCityIndex, let game = saveGame, game.cities.indices.contains(index)
    else { return nil }
    return game.cities[index]
  }

  func chooseAndOpen() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [UTType(filenameExtension: "imp") ?? .data]
    panel.canChooseDirectories = false
    panel.allowsMultipleSelection = false
    panel.message = "Choose an Imperialism II .imp save game"
    guard panel.runModal() == .OK, let url = panel.url else { return }
    open(url)
  }

  func open(_ url: URL) {
    do {
      let data = try Data(contentsOf: url)
      let game = try SaveGame(data: data)
      saveGame = game
      fileURL = url
      selectedTileIndex = nil
      selectedCityIndex = nil
      chosenOwner = game.playerNumber < 22 ? game.playerNumber : 0
      status =
        "Loaded \(url.lastPathComponent) — \(game.tiles.count) map fields, \(game.cities.count) provinces."
    } catch {
      status = "Could not open save: \(error.localizedDescription)"
    }
  }

  func save() {
    guard let game = saveGame, let url = fileURL else {
      status = "Open a saved game before saving."
      return
    }
    do {
      try game.encodedData().write(to: url, options: .atomic)
      status = "Saved changes to \(url.lastPathComponent)."
    } catch {
      status = "Could not save: \(error.localizedDescription)"
    }
  }

  func selectTile(_ index: Int) {
    guard saveGame?.tiles.indices.contains(index) == true else { return }
    selectedTileIndex = index
  }

  func selectCity(_ index: Int) {
    guard saveGame?.cities.indices.contains(index) == true else { return }
    selectedCityIndex = index
  }

  func setTileByte(_ index: Int, offset: Int, value: UInt8) {
    guard let game = saveGame, game.tiles.indices.contains(index),
      (0..<GameData.tileSize).contains(offset)
    else { return }
    if offset == 22 {
      setTerrain(index, id: value)
      return
    }
    var updated = game
    updated.tiles[index].bytes[offset] = value
    saveGame = updated
  }

  func setTerrain(_ index: Int, id: UInt8) {
    guard var game = saveGame, game.tiles.indices.contains(index) else { return }
    Self.updateTerrainAndTransitions(tileIndex: index, graphic: id, tiles: &game.tiles)
    saveGame = game
  }

  func setResource(_ index: Int, id: UInt8) {
    setTileByte(index, offset: 21, value: id)
  }

  func setTileOwner(_ index: Int, owner: UInt8) {
    guard var game = saveGame, game.tiles.indices.contains(index) else { return }
    game.tiles[index].bytes[4] = owner
    game.tiles[index].bytes[5] = owner
    if let cityIndex = game.cities.firstIndex(where: { $0.tileIndex == index }) {
      game.cities[cityIndex].bytes[0] = owner
      game.cities[cityIndex].bytes[1] = owner
    }
    saveGame = game
  }

  func setProvinceOwner(_ tileIndex: Int, owner: UInt8) {
    guard var game = saveGame, game.tiles.indices.contains(tileIndex) else { return }
    let selected = game.tiles[tileIndex]
    for index in game.tiles.indices
    where game.tiles[index].provinceID == selected.provinceID
      && game.tiles[index].isSea == selected.isSea
    {
      game.tiles[index].bytes[4] = owner
      game.tiles[index].bytes[5] = owner
    }
    for index in game.cities.indices where game.tiles.indices.contains(game.cities[index].tileIndex)
    {
      let seat = game.tiles[game.cities[index].tileIndex]
      if seat.provinceID == selected.provinceID && seat.isSea == selected.isSea {
        game.cities[index].bytes[0] = owner
        game.cities[index].bytes[1] = owner
      }
    }
    saveGame = game
  }

  func setCityOwner(_ index: Int, owner: UInt8) {
    editCity(index, offset: 0, value: owner)
    editCity(index, offset: 1, value: owner)
  }

  func setCityFort(_ index: Int, level: UInt8) {
    editCity(index, offset: 3, value: level)
  }

  func setCityExpanded(_ index: Int, expanded: Bool) {
    editCity(index, offset: 2, value: expanded ? 1 : 0)
  }

  func editCityByte(_ index: Int, offset: Int, value: UInt8) {
    guard let game = saveGame, game.cities.indices.contains(index),
      game.cities[index].bytes.indices.contains(offset)
    else { return }
    var updated = game
    updated.cities[index].bytes[offset] = value
    saveGame = updated
  }

  func revealMap(for player: UInt8?) {
    guard var game = saveGame else {
      status = "Open a saved game first."
      return
    }
    for index in game.tiles.indices {
      if let player {
        if game.tiles[index].bytes[29] > 0 { continue }
        game.tiles[index].bytes[31] &= ~UInt8(1 << player)
      } else {
        game.tiles[index].bytes[31] = 0
      }
    }
    saveGame = game
    status =
      player.map { "Map revealed for \(GameData.country($0))." } ?? "Map revealed for all players."
  }

  func hideMap(for player: UInt8?) {
    guard var game = saveGame else {
      status = "Open a saved game first."
      return
    }
    for index in game.tiles.indices {
      if let player {
        game.tiles[index].bytes[31] |= UInt8(1 << player)
      } else {
        game.tiles[index].bytes[31] = 255
      }
    }
    saveGame = game
    status =
      player.map { "Map hidden for \(GameData.country($0))." } ?? "Map hidden for all players."
  }

  func revealResources(for player: UInt8?) {
    guard var game = saveGame else {
      status = "Open a saved game first."
      return
    }
    let mask: UInt8 = player.map { UInt8(1 << $0) } ?? 127
    for index in game.tiles.indices {
      let tile = game.tiles[index]
      guard (8...11).contains(tile.bytes[22]), !(24...27).contains(tile.bytes[21]) else { continue }
      game.tiles[index].bytes[17] |= mask
    }
    saveGame = game
    status =
      player.map { "Resources revealed for \(GameData.country($0))." }
      ?? "Resources revealed for all players."
  }

  func zoomIn() { zoom = min(4, (zoom * 1.25 * 100).rounded() / 100) }
  func zoomOut() { zoom = max(0.2, (zoom / 1.25 * 100).rounded() / 100) }
  func resetZoom() { zoom = 1 }

  private func editCity(_ index: Int, offset: Int, value: UInt8) {
    guard let game = saveGame, game.cities.indices.contains(index) else { return }
    var updated = game
    updated.cities[index].bytes[offset] = value
    saveGame = updated
  }

  private static let directionMasks: [UInt8] = [1, 2, 4, 8, 16, 32]

  static func neighborIndex(_ tileIndex: Int, direction: Int) -> Int {
    guard (0..<GameData.tileCount).contains(tileIndex), (0..<6).contains(direction) else {
      return -1
    }
    let row = tileIndex / GameData.mapWidth + 1
    let column = tileIndex % GameData.mapWidth + 1
    let evenRow = row.isMultiple(of: 2)
    var targetRow = row
    var targetColumn = column
    switch direction {
    case 0:
      targetRow -= 1
      targetColumn += evenRow ? 0 : -1
    case 1:
      targetRow -= 1
      targetColumn += evenRow ? 1 : 0
    case 2: targetColumn += 1
    case 3:
      targetRow += 1
      targetColumn += evenRow ? 1 : 0
    case 4:
      targetRow += 1
      targetColumn += evenRow ? 0 : -1
    case 5: targetColumn -= 1
    default: return -1
    }
    guard (1...GameData.mapHeight).contains(targetRow),
      (1...GameData.mapWidth).contains(targetColumn)
    else { return -1 }
    return (targetRow - 1) * GameData.mapWidth + targetColumn - 1
  }

  static func updateTerrainAndTransitions(tileIndex: Int, graphic: UInt8, tiles: inout [TileRecord])
  {
    guard tiles.indices.contains(tileIndex) else { return }
    tiles[tileIndex].bytes[22] = graphic
    synchronizeTerrain(graphic, tileIndex: tileIndex, tiles: &tiles)
    recalculateTransitions(tileIndex: tileIndex, tiles: &tiles)
    for direction in 0..<6 {
      let neighbor = neighborIndex(tileIndex, direction: direction)
      if neighbor >= 0 { recalculateTransitions(tileIndex: neighbor, tiles: &tiles) }
    }
  }

  private static func synchronizeTerrain(
    _ graphic: UInt8, tileIndex: Int, tiles: inout [TileRecord]
  ) {
    var bytes = tiles[tileIndex].bytes
    bytes[22] = graphic
    switch graphic {
    case 0:
      bytes[1] = 5
      bytes[2] = 0
      bytes[21] = 255
      bytes[23] = 255
      bytes[24] = 255
      bytes[29] = 0
    case 1:
      bytes[1] = 0
      bytes[2] = 0
      if [1, 9, 255].contains(bytes[21]) { bytes[21] = 255 }
      bytes[24] = 0
    case 2:
      bytes[1] = 0
      bytes[2] = 0
      bytes[21] = 6
      bytes[24] = 0
    case 3:
      bytes[1] = 0
      bytes[2] = 0
      bytes[21] = 22
      bytes[24] = 0
    case 4:
      bytes[1] = 0
      bytes[2] = 0
      bytes[21] = 10
      bytes[24] = 0
    case 5:
      bytes[1] = 7
      bytes[2] = 0
      bytes[21] = 20
      bytes[24] = 0
    case 6:
      bytes[1] = 7
      bytes[2] = 0
      bytes[21] = 23
      bytes[24] = 0
    case 7:
      bytes[1] = 2
      bytes[2] = 0
      bytes[21] = 0
      bytes[24] = 0
      if (1...3).contains(bytes[29]) { bytes[29] = 0 }
    case 8, 9:
      bytes[1] = graphic == 8 ? 2 : 3
      bytes[2] = graphic == 9 ? 1 : 0
      let mineral = (2...5).contains(bytes[21]) || (24...27).contains(bytes[21])
      if !mineral { bytes[21] = 255 }
      bytes[24] = 0
      if graphic == 9 {
        bytes[29] = 0
        bytes[16] = 0
      } else if (1...3).contains(bytes[29]) {
        bytes[29] = 0
      }
    case 10:
      bytes[1] = 4
      bytes[2] = 0
      bytes[21] = 255
      bytes[24] = 0
      if (1...3).contains(bytes[29]) { bytes[29] = 0 }
    case 11, 12:
      bytes[1] = 6
      bytes[2] = 0
      bytes[21] = 255
      bytes[24] = 0
      if (1...3).contains(bytes[29]) { bytes[29] = 0 }
    case 13, 15:
      bytes[1] = 1
      bytes[2] = 0
      bytes[21] = 1
      bytes[24] = 0
    case 14:
      bytes[1] = 4
      bytes[2] = 0
      bytes[21] = 2
      bytes[24] = 0
    case 16:
      bytes[1] = 7
      bytes[2] = 0
      bytes[21] = 7
      bytes[24] = 0
    case 17:
      bytes[1] = 7
      bytes[2] = 0
      bytes[21] = 8
      bytes[24] = 0
    case 18:
      bytes[1] = 6
      bytes[2] = 0
      bytes[21] = 9
      bytes[24] = 0
    default:
      break
    }
    tiles[tileIndex].bytes = bytes
    if graphic == 0 {
      return
    }
    guard tiles[tileIndex].bytes[23] == 255 else { return }
    var province: UInt8 = 255
    for direction in 0..<6 {
      let neighbor = neighborIndex(tileIndex, direction: direction)
      if neighbor >= 0, tiles[neighbor].bytes[23] != 255 {
        province = tiles[neighbor].bytes[23]
        break
      }
    }
    if province == 255 { province = 0 }
    tiles[tileIndex].bytes[23] = province
  }

  private static func rotateRight6(_ value: UInt8) -> UInt8 {
    ((value >> 1) | ((value & 1) << 5)) & 0x3F
  }

  private static func recalculateTransitions(tileIndex: Int, tiles: inout [TileRecord]) {
    let category = tiles[tileIndex].bytes[1]
    var mountainMask: UInt8 = 0
    var hillMask: UInt8 = 0
    var coastMask: UInt8 = 0
    var sameTerrainMask: UInt8 = 0
    for direction in 0..<6 {
      let neighbor = neighborIndex(tileIndex, direction: direction)
      guard neighbor >= 0 else { continue }
      let other = tiles[neighbor].bytes
      switch category {
      case 5:
        if other[1] != 5 { mountainMask |= directionMasks[direction] }
      case 3:
        if other[1] == 3 {
          mountainMask |= directionMasks[direction]
        } else if other[1] == 2 {
          hillMask |= directionMasks[direction]
        } else if other[1] == 5 {
          coastMask |= directionMasks[direction]
        }
      case 2:
        if other[1] == 2 {
          hillMask |= directionMasks[direction]
        } else if other[1] == 3 {
          mountainMask |= directionMasks[direction]
        } else if other[1] == 5 {
          coastMask |= directionMasks[direction]
        }
      default:
        if other[1] == 5 { coastMask |= directionMasks[direction] }
        let visual = tiles[tileIndex].bytes[22]
        let otherVisual = other[22]
        if visual == otherVisual || ([12, 18].contains(visual) && [12, 18].contains(otherVisual)) {
          sameTerrainMask |= directionMasks[direction]
        }
      }
    }
    switch category {
    case 5:
      tiles[tileIndex].bytes[15] = rotateRight6(mountainMask)
      tiles[tileIndex].bytes[14] = 0
      tiles[tileIndex].bytes[13] = 0
    case 3, 2:
      tiles[tileIndex].bytes[14] = rotateRight6(category == 3 ? mountainMask : hillMask)
      tiles[tileIndex].bytes[15] = rotateRight6(category == 3 ? hillMask : mountainMask)
      tiles[tileIndex].bytes[13] = rotateRight6(coastMask)
    default:
      tiles[tileIndex].bytes[14] = rotateRight6(sameTerrainMask)
      tiles[tileIndex].bytes[15] = 0
      tiles[tileIndex].bytes[13] = rotateRight6(coastMask)
    }
  }
}
