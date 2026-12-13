// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Imperialism2SGEditor",
  platforms: [.macOS(.v15)],
  products: [
    .executable(name: "Imperialism2SGEditor", targets: ["Imperialism2SGEditor"])
  ],
  targets: [
    .executableTarget(
      name: "Imperialism2SGEditor",
      resources: [.process("Resources")]
    ),
    .testTarget(
      name: "Imperialism2SGEditorTests",
      dependencies: ["Imperialism2SGEditor"]
    ),
  ]
)
