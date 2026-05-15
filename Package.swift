// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "crisp-utils-ios",
  platforms: [.iOS(.v14), .macOS(.v11), .macCatalyst(.v14)],
  products: [
    .library(name: "CrispDomain", targets: ["CrispDomain"]),
    .library(name: "CrispLogging", targets: ["CrispLogging"]),
    .library(name: "CrispUtils", targets: ["CrispUtils"]),
  ],
  targets: [
    .target(name: "CrispDomain", dependencies: ["CrispUtils"]),
    .target(name: "CrispLogging"),
    .target(name: "CrispUtils"),
    .testTarget(name: "CrispDomainTests", dependencies: ["CrispDomain"]),
    .testTarget(name: "CrispUtilsTests", dependencies: ["CrispUtils"]),
  ],
  swiftLanguageModes: [.v6],
)
