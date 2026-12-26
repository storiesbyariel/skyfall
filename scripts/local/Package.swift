// swift-tools-version: 6.2
import PackageDescription
let package = Package(name:"skyfall",defaultLocalization:"en",platforms:[.macOS(.v26)],targets:[
.target(name:"SkyfallLiteRT"),
.target(name:"SkyfallCore",dependencies:["SkyfallLiteRT"]),
.target(name:"CSherpaOnnx", publicHeadersPath:"include"),
.target(name:"SkyfallVoice", dependencies:["SkyfallCore","CSherpaOnnx"]),
.target(name:"SkyfallL10n",resources:[.process("Resources")]),
.target(name:"SkyfallSession",dependencies:["SkyfallCore","SkyfallVoice"]),
.target(name:"SkyfallOnboarding",dependencies:["SkyfallCore","SkyfallSession","SkyfallL10n"],resources:[.copy("Resources/app_icon_mark.png")]),
.executableTarget(name:"SkyfallApp",dependencies:["SkyfallSession","SkyfallOnboarding","SkyfallVoice","SkyfallL10n"])
])
