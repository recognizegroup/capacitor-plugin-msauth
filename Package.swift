// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "RecognizebvCapacitorPluginMsauth",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "RecognizebvCapacitorPluginMsauth",
            targets: ["MsAuthPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0"),
        .package(url: "https://github.com/AzureAD/microsoft-authentication-library-for-objc.git", from: "1.7.0")
    ],
    targets: [
        .target(
            name: "MsAuthPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor"),
                .product(name: "MSAL", package: "microsoft-authentication-library-for-objc")
            ],
            path: "ios/Plugin",
            exclude: ["Info.plist", "Plugin.h"])
    ]
)
