import SwiftUI

struct ContentView: View {
  @ObservedObject var model: EditorModel
  @State private var section = 0

  var body: some View {
    VStack(spacing: 0) {
      HStack(spacing: 12) {
        Button {
          model.chooseAndOpen()
        } label: {
          Label("Open Save…", systemImage: "folder")
        }
        .keyboardShortcut("o", modifiers: .command)

        Button {
          model.save()
        } label: {
          Label("Save Changes", systemImage: "square.and.arrow.down")
        }
        .keyboardShortcut("s", modifiers: .command)
        .disabled(model.saveGame == nil)

        Text(model.fileURL?.lastPathComponent ?? "Imperialism II Save Game Editor")
          .fontWeight(.semibold)
          .lineLimit(1)
          .truncationMode(.middle)
          .frame(maxWidth: .infinity, alignment: .leading)

        Picker("Section", selection: $section) {
          Text("Overview").tag(0)
          Text("Map Editor").tag(1)
          Text("Cities / Provinces").tag(2)
        }
        .pickerStyle(.segmented)
        .frame(width: 390)
      }
      .padding(12)

      Divider()
      if model.saveGame == nil {
        EmptyStateView(open: model.chooseAndOpen)
      } else {
        switch section {
        case 0: OverviewView(model: model)
        case 1: MapEditorView(model: model)
        default: CitiesEditorView(model: model)
        }
      }
      Divider()
      Text(model.status)
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
    }
  }
}

private struct EmptyStateView: View {
  let open: () -> Void

  var body: some View {
    VStack(spacing: 16) {
      Image(systemName: "map")
        .font(.system(size: 48))
        .foregroundStyle(.secondary)
      Text("Open an Imperialism II save game")
        .font(.title2)
      Text("The original file is preserved. Edits change only the map and province records.")
        .foregroundStyle(.secondary)
      Button("Choose .imp File…", action: open)
        .buttonStyle(.borderedProminent)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

private struct OverviewView: View {
  @ObservedObject var model: EditorModel
  private let columns = [GridItem(.adaptive(minimum: 280), alignment: .top)]

  var body: some View {
    if let game = model.saveGame {
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          GroupBox("Save details") {
            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 8) {
              GridRow {
                Text("Save name").foregroundStyle(.secondary)
                Text(game.saveName)
              }
              GridRow {
                Text("Player").foregroundStyle(.secondary)
                Text("\(game.playerName) (\(GameData.country(game.playerNumber)))")
              }
              GridRow {
                Text("Map key").foregroundStyle(.secondary)
                Text(game.mapKey)
              }
              GridRow {
                Text("Map fields").foregroundStyle(.secondary)
                Text("\(game.tiles.count)")
              }
              GridRow {
                Text("Provinces").foregroundStyle(.secondary)
                Text("\(game.cities.count)")
              }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(8)
          }

          HStack(spacing: 10) {
            Button("Hide map for everyone") { model.hideMap(for: nil) }
            Button("Reveal map for everyone") { model.revealMap(for: nil) }
            Button("Reveal resources for everyone") { model.revealResources(for: nil) }
          }

          LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(game.countries) { country in
              HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 3)
                  .fill(countryColor(country.number))
                  .frame(width: 25, height: 25)
                  .overlay(Text("\(country.number)").font(.caption.bold()).foregroundStyle(.black))
                Text(country.name).frame(maxWidth: .infinity, alignment: .leading)
                if country.isMajorPower {
                  Button("Reveal") { model.revealMap(for: UInt8(country.number)) }
                  Button("Hide") { model.hideMap(for: UInt8(country.number)) }
                  Button("Resources") { model.revealResources(for: UInt8(country.number)) }
                }
              }
              .padding(8)
              .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
            }
          }
        }
        .padding(16)
      }
    }
  }
}

private struct MapEditorView: View {
  @ObservedObject var model: EditorModel
  private var baseWidth: CGFloat { CGFloat(GameData.mapWidth * 36 + 18) }
  private var baseHeight: CGFloat { CGFloat(GameData.mapHeight * 36) }

  var body: some View {
    HStack(spacing: 0) {
      VStack(spacing: 0) {
        HStack(spacing: 8) {
          Toggle("Assign owner on click", isOn: $model.autoAssignOwner)
          Toggle("Whole province", isOn: $model.assignProvince)
            .disabled(!model.autoAssignOwner)
          OwnerPicker(model: model, title: "Owner", selection: $model.chosenOwner)
            .frame(width: 190)
          Spacer()
          Text("Zoom").fontWeight(.semibold)
          Button("−") { model.zoomOut() }.keyboardShortcut("-", modifiers: .command)
          Slider(value: $model.zoom, in: 0.2...4, step: 0.05).frame(width: 130)
          Button("+") { model.zoomIn() }.keyboardShortcut("+", modifiers: .command)
          Button("\(Int((model.zoom * 100).rounded()))%") { model.resetZoom() }
            .keyboardShortcut("0", modifiers: .command)
        }
        .padding(10)
        Divider()

        if let game = model.saveGame {
          ScrollView([.horizontal, .vertical]) {
            LazyVStack(spacing: 0) {
              ForEach(0..<GameData.mapHeight, id: \.self) { row in
                LazyHStack(spacing: 0) {
                  ForEach(0..<GameData.mapWidth, id: \.self) { column in
                    let index = row * GameData.mapWidth + column
                    MapTileButton(
                      tile: game.tiles[index],
                      selected: model.selectedTileIndex == index,
                      cityName: game.provinceName(for: game.tiles[index]),
                      action: { select(index) }
                    )
                  }
                }
                .padding(.leading, row.isMultiple(of: 2) ? 18 : 0)
              }
            }
            .frame(width: baseWidth, height: baseHeight, alignment: .topLeading)
            .scaleEffect(model.zoom, anchor: .topLeading)
            .frame(
              width: baseWidth * model.zoom, height: baseHeight * model.zoom, alignment: .topLeading
            )
            .padding(8)
          }
          .background(.black.opacity(0.9))
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)

      Divider()
      TileInspector(model: model)
        .frame(width: 320)
    }
  }

  private func select(_ index: Int) {
    if model.autoAssignOwner {
      guard model.saveGame?.tiles.indices.contains(index) == true else { return }
      if model.assignProvince {
        model.setProvinceOwner(index, owner: model.chosenOwner)
      } else {
        model.setTileOwner(index, owner: model.chosenOwner)
      }
    } else {
      model.selectTile(index)
    }
  }
}

private struct MapTileButton: View {
  let tile: TileRecord
  let selected: Bool
  let cityName: String?
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      ZStack(alignment: .topLeading) {
        Artwork.image(tile.terrain.artwork)
          .resizable()
          .interpolation(.high)
          .frame(width: 36, height: 36)
        if let building = tile.building {
          Image(systemName: building.0)
            .font(.system(size: 14, weight: .black))
            .foregroundStyle(.white, .black.opacity(0.7))
            .frame(width: 36, height: 36)
            .help(building.1)
        }
        if tile.owner < 6 {
          RoundedRectangle(cornerRadius: 1)
            .fill(countryColor(Int(tile.owner)))
            .frame(width: 7, height: 7)
            .overlay(RoundedRectangle(cornerRadius: 1).stroke(.white, lineWidth: 0.6))
            .padding(2)
        }
        if tile.bytes[21] != 255, let resource = tile.resource {
          Artwork.image(resource.artwork)
            .resizable()
            .frame(width: 15, height: 12)
            .frame(width: 18, height: 16, alignment: .bottomLeading)
            .offset(x: 1, y: 19)
        }
        if selected {
          Rectangle().stroke(.pink, lineWidth: 3).padding(1)
        }
      }
      .frame(width: 36, height: 36)
      .clipped()
    }
    .buttonStyle(.plain)
    .help("Field \(tile.index) — \(cityName ?? tile.terrain.name) — \(buildingDescription)")
    .accessibilityLabel("Map field \(tile.index), \(tile.terrain.name)")
  }

  private var buildingDescription: String { tile.building?.1 ?? "No building" }
}

private struct TileInspector: View {
  @ObservedObject var model: EditorModel

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 12) {
        Text("Field properties").font(.headline)
        if let tile = model.selectedTile {
          Text("\(model.saveGame?.provinceName(for: tile) ?? "Open water")")
            .font(.subheadline.bold())
          Text(
            "Row \(tile.index / GameData.mapWidth + 1), column \(tile.index % GameData.mapWidth + 1) · index \(tile.index)"
          )
          .font(.caption)
          .foregroundStyle(.secondary)
          Text("Province ID: \(tile.provinceID) · \(tile.isSea ? "Sea" : "Land")")
            .font(.caption)

          Picker(
            "Visual terrain",
            selection: Binding(
              get: { model.selectedTile?.bytes[22] ?? tile.bytes[22] },
              set: { model.setTerrain(tile.index, id: $0) }
            )
          ) {
            ForEach(GameData.terrains) { terrain in
              Text(terrain.name).tag(terrain.id)
            }
          }
          Picker(
            "Production",
            selection: Binding(
              get: { model.selectedTile?.bytes[21] ?? tile.bytes[21] },
              set: { model.setResource(tile.index, id: $0) }
            )
          ) {
            ForEach(GameData.resources) { resource in
              Text(resource.name).tag(resource.id)
            }
          }
          OwnerPicker(
            model: model, title: "Owner player",
            selection: Binding(
              get: { model.selectedTile?.owner ?? tile.owner },
              set: { model.setTileOwner(tile.index, owner: $0) }
            ))

          DisclosureGroup("Raw tile bytes (40)") {
            RawByteEditor(bytes: tile.bytes, labels: GameData.tileByteNames) { offset, value in
              model.setTileByte(tile.index, offset: offset, value: value)
            }
          }
        } else {
          Text(
            "Select a map field to inspect and edit its terrain, production, owner, or raw bytes."
          )
          .foregroundStyle(.secondary)
        }
      }
      .padding(12)
    }
  }
}

private struct CitiesEditorView: View {
  @ObservedObject var model: EditorModel

  var body: some View {
    HSplitView {
      List(selection: $model.selectedCityIndex) {
        if let cities = model.saveGame?.cities {
          ForEach(cities) { city in
            VStack(alignment: .leading, spacing: 3) {
              Text(city.name)
              Text("\(GameData.country(city.owner)) · fort \(city.fortLevel)")
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .tag(city.index as Int?)
          }
        }
      }
      .listStyle(.sidebar)
      .frame(minWidth: 220, idealWidth: 280)

      CityInspector(model: model)
        .frame(minWidth: 440)
    }
  }
}

private struct CityInspector: View {
  @ObservedObject var model: EditorModel

  var body: some View {
    ScrollView {
      if let city = model.selectedCity {
        VStack(alignment: .leading, spacing: 14) {
          Text(city.name).font(.title2.bold())
          Text("Province record \(city.index) · seat tile \(city.tileIndex)")
            .foregroundStyle(.secondary)
          OwnerPicker(
            model: model, title: "Owner",
            selection: Binding(
              get: { model.selectedCity?.owner ?? city.owner },
              set: { model.setCityOwner(city.index, owner: $0) }
            ))
          Picker(
            "Fort level",
            selection: Binding(
              get: { model.selectedCity?.fortLevel ?? city.fortLevel },
              set: { model.setCityFort(city.index, level: $0) }
            )
          ) {
            Text("None").tag(UInt8(0))
            Text("Palisade").tag(UInt8(1))
            Text("Fort").tag(UInt8(2))
            Text("Citadel").tag(UInt8(3))
          }
          .pickerStyle(.segmented)
          Toggle(
            "Expanded",
            isOn: Binding(
              get: { model.selectedCity?.isExpanded ?? city.isExpanded },
              set: { model.setCityExpanded(city.index, expanded: $0) }
            ))
          DisclosureGroup("Raw province bytes (\(city.bytes.count))") {
            RawByteEditor(
              bytes: city.bytes, labels: city.bytes.indices.map(GameData.provinceByteName)
            ) { offset, value in
              model.editCityByte(city.index, offset: offset, value: value)
            }
          }
        }
        .padding(18)
      } else {
        Text("Select a city / province to edit its owner, fort, expansion, or raw bytes.")
          .foregroundStyle(.secondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .padding()
      }
    }
  }
}

private struct OwnerPicker: View {
  @ObservedObject var model: EditorModel
  let title: String
  let selection: Binding<UInt8>

  var body: some View {
    Picker(title, selection: selection) {
      if let countries = model.saveGame?.countries {
        ForEach(countries) { country in
          Text("\(country.number) · \(country.name)").tag(UInt8(country.number))
        }
      }
      Text("255 · Wilderness / Sea").tag(UInt8(255))
    }
  }
}

private struct RawByteEditor: View {
  let bytes: [UInt8]
  let labels: [String]
  let onChange: (Int, UInt8) -> Void
  private let columns = [GridItem(.adaptive(minimum: 145), spacing: 8)]

  var body: some View {
    LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
      ForEach(bytes.indices, id: \.self) { offset in
        HStack(spacing: 4) {
          Text("[\(offset)]")
            .font(.system(.caption2, design: .monospaced))
            .foregroundStyle(.secondary)
            .frame(width: 32, alignment: .trailing)
          Text(labels[offset])
            .font(.caption2)
            .lineLimit(1)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, alignment: .leading)
          TextField(
            "",
            text: Binding(
              get: { String(bytes[offset]) },
              set: { if let value = UInt8($0) { onChange(offset, value) } }
            )
          )
          .textFieldStyle(.roundedBorder)
          .font(.system(.caption, design: .monospaced))
          .frame(width: 48)
          .accessibilityLabel("Byte \(offset), \(labels[offset])")
        }
      }
    }
    .padding(.vertical, 8)
  }
}

@MainActor
private enum Artwork {
  private static var cache: [String: NSImage] = [:]

  static func image(_ name: String) -> Image {
    if let cached = cache[name] { return Image(nsImage: cached) }
    let extensions = ["jpg", "png"]
    for fileExtension in extensions {
      if let url = Bundle.module.url(forResource: name, withExtension: fileExtension),
        let image = NSImage(contentsOf: url)
      {
        cache[name] = image
        return Image(nsImage: image)
      }
    }
    return Image(systemName: "photo")
  }
}

private func countryColor(_ number: Int) -> Color {
  switch number {
  case 0: .blue
  case 1: .red
  case 2: .cyan
  case 3: .orange
  case 4: Color(red: 0.0, green: 0.8, blue: 0.2)
  case 5: .yellow
  default: .gray
  }
}
