// swift-tools-version: 5.9
import PackageDescription
let package = Package(name: "GitaCore", platforms: [.macOS(.v13), .iOS(.v17)], products: [.library(name:"GitaCore",targets:["GitaCore"])], targets:[.target(name:"GitaCore",path:"Sources/Core"),.testTarget(name:"GitaCoreTests",dependencies:["GitaCore"],path:"Tests/GitaCoreTests")])
