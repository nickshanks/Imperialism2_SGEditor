import Foundation
import XCTest

@testable import Imperialism2SGEditor

final class SaveGameTests: XCTestCase {
  func testParsesSaveMetadataMapAndProvince() throws {
    let game = try SaveGame(data: makeSave())

    XCTAssertEqual(game.saveName, "Test Campaign")
    XCTAssertEqual(game.playerNumber, 1)
    XCTAssertEqual(game.playerName, "England")
    XCTAssertEqual(game.mapKey, "ABC123")
    XCTAssertEqual(game.tiles.count, 6_480)
    XCTAssertEqual(game.cities.count, 1)
    XCTAssertEqual(game.cities[0].name, "Paris")
    XCTAssertEqual(game.cities[0].fortLevel, 2)
    XCTAssertTrue(game.cities[0].isExpanded)
    XCTAssertEqual(game.tiles[0].bytes[23], 0)
  }

  func testEncodingPreservesUnknownBytesAndOriginalFileLayout() throws {
    let source = makeSave()
    var game = try SaveGame(data: source)
    let tileOffset = game.tileDataOffset
    let cityOffset = game.cityDataOffset
    game.tiles[0].bytes[4] = 4
    game.cities[0].bytes[3] = 3

    let encoded = game.encodedData()
    var expected = Array(source)
    expected[tileOffset + 4] = 4
    expected[cityOffset + 3] = 3

    XCTAssertEqual(encoded, Data(expected))
    XCTAssertEqual(Array(encoded.suffix(4)), [255, 255, 0xDE, 0xAD])
    XCTAssertEqual(Array(encoded[100..<104]), [0xA1, 0xB2, 0xC3, 0xD4])
  }

  func testRejectsInvalidAndTruncatedFilesWithoutOutOfBoundsReads() {
    XCTAssertThrowsError(try SaveGame(data: Data([1, 2, 3, 4, 5]))) { error in
      XCTAssertEqual(error as? SaveGameError, .invalidHeader)
    }
    XCTAssertThrowsError(try SaveGame(data: Data("IBMAa".utf8)))

    let truncated = Data(repeating: 0, count: 7000).enumerated().map { index, value in
      index < 5 ? Array("IBMAa".utf8)[index] : value
    }
    XCTAssertThrowsError(try SaveGame(data: Data(truncated)))
  }

  func testRejectsTruncatedMapAndProvinceRecord() throws {
    let source = makeSave()
    let game = try SaveGame(data: source)
    let incompleteMap = Data(
      source.prefix(game.tileDataOffset + GameData.tileSize * (GameData.tileCount - 1)))
    XCTAssertThrowsError(try SaveGame(data: incompleteMap)) { error in
      XCTAssertEqual(error as? SaveGameError, .truncatedMap)
    }

    let incompleteProvince = Data(source.prefix(game.cityDataOffset + 20))
    XCTAssertThrowsError(try SaveGame(data: incompleteProvince)) { error in
      XCTAssertEqual(error as? SaveGameError, .invalidCityTable)
    }
  }

  private func makeSave() -> Data {
    var bytes = [UInt8](repeating: 0, count: 6_838)
    bytes.replaceSubrange(0..<5, with: "IBMAa".utf8)
    bytes.replaceSubrange(12..<25, with: "Test Campaign".utf8)
    bytes[100..<104] = [0xA1, 0xB2, 0xC3, 0xD4]
    bytes[6_527] = 1
    bytes.replaceSubrange(6_528..<6_535, with: "England".utf8)

    var countryTable: [UInt8] = []
    for name in GameData.countryNames {
      let nameBytes = Array(name.utf8)
      countryTable.append(UInt8(nameBytes.count))
      countryTable.append(contentsOf: nameBytes)
    }

    var marker = [UInt8](repeating: 0, count: 20)
    marker.replaceSubrange(0..<5, with: [26, 3, 0, 12, 3])
    marker[19] = 6
    marker.append(contentsOf: "ABC123".utf8)

    var tiles = [UInt8](repeating: 0, count: GameData.tileSize * GameData.tileCount)
    tiles[23] = 0
    tiles[4] = 1
    tiles[40 + 23] = 255
    tiles[40 + 4] = 255
    tiles[39] = 0x7E

    var city = [UInt8](repeating: 0, count: 214)
    city[0] = 1
    city[1] = 1
    city[2] = 1
    city[3] = 2
    city[68] = 0
    city[69] = 0
    city[208] = 5
    city.replaceSubrange(209..<214, with: "Paris".utf8)

    var file = bytes
    file.append(contentsOf: countryTable)
    file.append(contentsOf: marker)
    file.append(contentsOf: tiles)
    file.append(0)
    file.append(contentsOf: city)
    file.append(contentsOf: [255, 255, 0xDE, 0xAD])
    return Data(file)
  }
}
