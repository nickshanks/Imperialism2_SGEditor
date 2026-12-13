import SwiftUI

@main
struct Imperialism2SGEditorApp: App {
  @StateObject private var model = EditorModel()

  var body: some Scene {
    WindowGroup {
      ContentView(model: model)
        .frame(minWidth: 1050, minHeight: 700)
    }
    .defaultSize(width: 1450, height: 900)
  }
}
