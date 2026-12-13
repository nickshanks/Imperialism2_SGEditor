import Foundation

struct CountryRecord: Identifiable, Hashable {
  let number: Int
  let name: String
  let isMajorPower: Bool

  var id: Int { number }
}

struct TerrainDefinition: Identifiable, Hashable {
  let id: UInt8
  let name: String
  let artwork: String
}

struct ResourceDefinition: Identifiable, Hashable {
  let id: UInt8
  let name: String
  let artwork: String
}

enum GameData {
  static let mapWidth = 108
  static let mapHeight = 60
  static let tileCount = mapWidth * mapHeight
  static let tileSize = 40
  static let tileByteNames = [
    "State", "Terrain", "Elevation mask", "River exit", "Owner 1", "Owner 2", "Region",
    "Road direction",
    "Rail direction", "River delta", "Canal / coast", "Coast north", "Coast south",
    "Slope transition",
    "Peak transition", "Transition sprite", "Production level", "Discovered by", "Surveyed",
    "Yield bonus",
    "Mineral site", "Production type", "Visual terrain", "Province ID", "Land / sea", "Port zone",
    "Port country", "Reserved", "Infrastructure", "Building", "Reserved", "Map visibility",
    "Fort level",
    "Expanded", "Garrison", "Reserved", "Reserved", "Civilian ref low", "Civilian ref high",
    "Army ref",
  ]

  static let countryNames = [
    "France", "England", "Sweden", "Holland", "Portugal", "Spain", "Ireland", "Scotland",
    "Denmark", "Germany", "Italy", "Switzerland", "The Aztecs", "The Incas", "The Mayas",
    "The Taino", "The Iroquois", "The Sioux", "The Kwakiutl", "The Cherokee", "The Huron",
    "The Pueblo",
  ]

  static let terrains: [TerrainDefinition] = [
    .init(id: 0, name: "Sea", artwork: "sea"),
    .init(id: 1, name: "Plains", artwork: "plains"),
    .init(id: 2, name: "Cotton Plantation", artwork: "cotton"),
    .init(id: 3, name: "Livestock", artwork: "cattle"),
    .init(id: 4, name: "Horse Ranch", artwork: "horses"),
    .init(id: 5, name: "Grain Farm", artwork: "grain"),
    .init(id: 6, name: "Spice Orchard", artwork: "spices"),
    .init(id: 7, name: "Fertile Hills", artwork: "sheep"),
    .init(id: 8, name: "Barren Hills", artwork: "bhills"),
    .init(id: 9, name: "Mountains", artwork: "mountains"),
    .init(id: 11, name: "Desert", artwork: "desert"),
    .init(id: 12, name: "Tundra", artwork: "tundra"),
    .init(id: 13, name: "Hardwood Forest", artwork: "forest"),
    .init(id: 14, name: "Swamp (Tin)", artwork: "swamp_tin"),
    .init(id: 15, name: "Scrub Forest", artwork: "scrub_forest"),
    .init(id: 16, name: "Sugar Cane", artwork: "sugar_cane"),
    .init(id: 17, name: "Tobacco Plantation", artwork: "tobacco"),
    .init(id: 18, name: "Furry Tundra", artwork: "furs"),
  ]

  static let resources: [ResourceDefinition] = [
    .init(id: 0, name: "Wool", artwork: "rsheep"),
    .init(id: 1, name: "Timber", artwork: "rtimber"),
    .init(id: 2, name: "Tin", artwork: "rtin"),
    .init(id: 3, name: "Copper", artwork: "rcopper"),
    .init(id: 4, name: "Iron Ore", artwork: "riron_ore"),
    .init(id: 5, name: "Coal", artwork: "rcoal"),
    .init(id: 6, name: "Cotton", artwork: "rcotton"),
    .init(id: 7, name: "Sugar Cane", artwork: "rsugar_cane"),
    .init(id: 8, name: "Tobacco", artwork: "rtobacco"),
    .init(id: 9, name: "Fur", artwork: "rfurs"),
    .init(id: 10, name: "Horses", artwork: "rhorses"),
    .init(id: 20, name: "Grain", artwork: "rgrain"),
    .init(id: 21, name: "Fish", artwork: "rfish"),
    .init(id: 22, name: "Livestock", artwork: "rcattle"),
    .init(id: 23, name: "Spices", artwork: "rspice"),
    .init(id: 24, name: "Silver", artwork: "rsilver"),
    .init(id: 25, name: "Gold", artwork: "rgold"),
    .init(id: 26, name: "Gems", artwork: "rgems"),
    .init(id: 27, name: "Diamonds", artwork: "rdiamonds"),
    .init(id: 255, name: "None", artwork: "rnone"),
  ]

  static func terrain(_ id: UInt8) -> TerrainDefinition {
    terrains.first { $0.id == id } ?? terrains[1]
  }

  static func resource(_ id: UInt8) -> ResourceDefinition? {
    resources.first { $0.id == id }
  }

  static func country(_ number: UInt8) -> String {
    guard Int(number) < countryNames.count else { return "Unknown (\(number))" }
    return countryNames[Int(number)]
  }

  static func provinceByteName(_ offset: Int) -> String {
    switch offset {
    case 0: "Owner 1"
    case 1: "Owner 2"
    case 2: "Expanded"
    case 3: "Fort level"
    case 4: "Tile count"
    case 5: "Reserved"
    case 6: "Town size"
    case 7: "Port status"
    case 8: "Sugar"
    case 9: "Grain"
    case 10: "Slope"
    case 11: "Forest"
    case 12: "Wool"
    case 13: "Swamp"
    case 14: "Tin"
    case 15: "Silver"
    case 16: "Gold"
    case 17: "Gems"
    case 18: "Iron"
    case 19: "Copper"
    case 20: "Horses"
    case 22: "Spices"
    case 23: "Tobacco"
    case 24: "Cotton"
    case 25: "Fur"
    case 26: "Mine sites"
    case 28: "Coal"
    case 30: "Quarry"
    case 31: "Fiber"
    case 32...46: "Reserved / tally"
    case 47: "Unrest"
    case 48: "Militia"
    case 49: "Reserved"
    case 50: "Blockade"
    case 51: "Defense"
    case 52: "Threat"
    case 53: "Roughness"
    case 54: "Trade post"
    case 55...64: "Reserved"
    case 65: "Explored mask"
    case 66: "Reserved"
    case 67: "Strait"
    case 68...69: "Seat tile position"
    case 70...71: "Capital status"
    case 72...95: "Neighbor province table"
    case 96...119: "Border entry tiles"
    case 120...123: "Auxiliary tiles"
    case 124...187: "Province tile index"
    case 188...191: "Runtime pointer"
    case 192...195: "Economic value"
    case 196...199: "Tribal riches"
    case 200...203: "Development tier"
    case 204...207: "Governing country ID"
    case 208: "Name length"
    case 209...: "Name character"
    default: "Reserved"
    }
  }
}

struct TileRecord: Identifiable, Equatable {
  let index: Int
  var bytes: [UInt8]

  var id: Int { index }
  var terrain: TerrainDefinition { GameData.terrain(bytes[22]) }
  var resource: ResourceDefinition? { GameData.resource(bytes[21]) }
  var owner: UInt8 { bytes[4] }
  var provinceID: UInt8 { bytes[23] == 255 ? bytes[5] : bytes[23] }
  var isSea: Bool { bytes[23] == 255 }

  var building: (String, String)? {
    switch bytes[29] {
    case 0, 255: return nil
    case 4, 34, 38, 42, 46: return ("house.fill", "Town")
    case 54: return ("crown.fill", "Minor nation capital")
    case 55: return ("crown.fill", "Great power capital")
    case 62: return ("shield.fill", "Fort")
    case 63: return ("sailboat.fill", "Port")
    default: return ("building.2.fill", "Building (type \(bytes[29]))")
    }
  }
}

struct CityRecord: Identifiable, Equatable {
  let index: Int
  var bytes: [UInt8]

  var id: Int { index }
  var name: String {
    let count = min(Int(bytes[208]), max(0, bytes.count - 209))
    return String(decoding: bytes[209..<(209 + count)], as: UTF8.self)
  }
  var owner: UInt8 { bytes[0] }
  var fortLevel: UInt8 { bytes[3] }
  var isExpanded: Bool { bytes[2] == 1 }
  var tileIndex: Int { Int(bytes[68]) | (Int(bytes[69]) << 8) }
}

enum SaveGameError: LocalizedError, Equatable {
  case truncatedHeader
  case invalidHeader
  case truncatedCountryTable
  case mapNotFound
  case truncatedMap
  case invalidCityTable

  var errorDescription: String? {
    switch self {
    case .truncatedHeader: return "The file is too short to contain a save-game header."
    case .invalidHeader:
      return "This file does not have the Imperialism II save-game header (IBMAa)."
    case .truncatedCountryTable: return "The country table is incomplete or invalid."
    case .mapNotFound: return "Could not find a complete world map and province table in this save."
    case .truncatedMap: return "The world map data is truncated."
    case .invalidCityTable: return "The province table is truncated or malformed."
    }
  }
}

struct SaveGame {
  let originalData: Data
  let saveName: String
  let playerNumber: UInt8
  let playerName: String
  let mapKey: String
  let countries: [CountryRecord]
  var tiles: [TileRecord]
  var cities: [CityRecord]
  let tileDataOffset: Int
  let cityDataOffset: Int
  let cityDataLength: Int

  init(data: Data) throws {
    let bytes = Array(data)
    guard bytes.count >= 5 else { throw SaveGameError.truncatedHeader }
    guard Array(bytes[0..<5]) == Array("IBMAa".utf8) else { throw SaveGameError.invalidHeader }
    guard bytes.count > 6838 else { throw SaveGameError.truncatedCountryTable }

    let saveName = Self.decodeString(bytes, from: 12, length: min(28, max(0, bytes.count - 12)))
    let playerNumber = bytes.count > 6527 ? bytes[6527] : 255
    let playerName =
      bytes.count > 6528
      ? Self.decodeString(bytes, from: 6528, length: min(12, bytes.count - 6528)) : ""

    var cursor = 6838
    var countries: [CountryRecord] = []
    for number in 0..<GameData.countryNames.count {
      guard cursor < bytes.count else { throw SaveGameError.truncatedCountryTable }
      let length = Int(bytes[cursor])
      cursor += 1
      guard length <= bytes.count - cursor else { throw SaveGameError.truncatedCountryTable }
      let name = String(decoding: bytes[cursor..<(cursor + length)], as: UTF8.self)
      countries.append(CountryRecord(number: number, name: name, isMajorPower: number < 6))
      cursor += length
    }

    let layout = try Self.findMap(in: bytes, startingAt: cursor)
    guard playerNumber == 255 || Int(playerNumber) < GameData.countryNames.count else {
      throw SaveGameError.invalidHeader
    }

    originalData = data
    self.saveName = saveName
    self.playerNumber = playerNumber
    self.playerName = playerName
    mapKey = layout.mapKey
    self.countries = countries
    tiles = layout.tiles
    cities = layout.cities
    tileDataOffset = layout.tileOffset
    cityDataOffset = layout.cityOffset
    cityDataLength = layout.cityDataLength
  }

  func encodedData() -> Data {
    var bytes = Array(originalData)
    let tileBytes = tiles.flatMap(\.bytes)
    let cityBytes = cities.flatMap(\.bytes)
    bytes.replaceSubrange(tileDataOffset..<(tileDataOffset + tileBytes.count), with: tileBytes)
    bytes.replaceSubrange(cityDataOffset..<(cityDataOffset + cityDataLength), with: cityBytes)
    return Data(bytes)
  }

  func provinceName(for tile: TileRecord) -> String? {
    guard !tile.isSea else { return nil }
    return cities.first { city in
      tiles.indices.contains(city.tileIndex) && tiles[city.tileIndex].provinceID == tile.provinceID
    }?.name
  }

  private struct Layout {
    let mapKey: String
    let tileOffset: Int
    let cityOffset: Int
    let cityDataLength: Int
    let tiles: [TileRecord]
    let cities: [CityRecord]
  }

  private static func findMap(in bytes: [UInt8], startingAt start: Int) throws -> Layout {
    guard bytes.count >= GameData.tileSize * GameData.tileCount else {
      throw SaveGameError.mapNotFound
    }
    let lastMarker = bytes.count - 20
    guard start <= lastMarker else { throw SaveGameError.mapNotFound }
    var foundMapMarker = false
    var foundCompleteMap = false
    for marker in start...lastMarker {
      guard bytes[marker] == 26, bytes[marker + 1] == 3, bytes[marker + 2] == 0,
        bytes[marker + 3] == 12, bytes[marker + 4] == 3
      else { continue }
      foundMapMarker = true
      let keyLength = Int(bytes[marker + 19])
      let tileOffset = marker + 20 + keyLength
      let tileEnd = tileOffset + GameData.tileSize * GameData.tileCount
      guard tileEnd < bytes.count else { continue }
      foundCompleteMap = true

      var cityOffset = tileEnd
      if bytes[cityOffset] == 0 { cityOffset += 1 }
      guard let (cities, cityEnd) = parseCities(bytes, from: cityOffset) else { continue }
      let mapKey = decodeString(bytes, from: marker + 20, length: keyLength)
      return Layout(
        mapKey: mapKey,
        tileOffset: tileOffset,
        cityOffset: cityOffset,
        cityDataLength: cityEnd - cityOffset,
        tiles: (0..<GameData.tileCount).map { index in
          let offset = tileOffset + index * GameData.tileSize
          return TileRecord(
            index: index, bytes: Array(bytes[offset..<(offset + GameData.tileSize)]))
        },
        cities: cities
      )
    }
    if foundCompleteMap { throw SaveGameError.invalidCityTable }
    if foundMapMarker { throw SaveGameError.truncatedMap }
    throw SaveGameError.mapNotFound
  }

  private static func parseCities(_ bytes: [UInt8], from start: Int) -> ([CityRecord], Int)? {
    guard start < bytes.count else { return nil }
    var offset = start
    var cities: [CityRecord] = []
    while offset + 1 < bytes.count, cities.count < 153 {
      if bytes[offset] == 255 && bytes[offset + 1] == 255 {
        return cities.isEmpty ? nil : (cities, offset)
      }
      guard offset + 209 <= bytes.count else { return nil }
      let length = Int(bytes[offset + 208])
      let recordLength = 209 + length
      guard recordLength <= bytes.count - offset else { return nil }
      cities.append(
        CityRecord(index: cities.count, bytes: Array(bytes[offset..<(offset + recordLength)])))
      offset += recordLength
    }
    return nil
  }

  private static func decodeString(_ bytes: [UInt8], from offset: Int, length: Int) -> String {
    guard offset >= 0, length > 0, offset < bytes.count else { return "" }
    let end = min(bytes.count, offset + length)
    let content = bytes[offset..<end].prefix { $0 != 0 }
    return String(decoding: content, as: UTF8.self)
  }
}
