// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// Flutter SwiftPM manifest for the vendored paddle_ocr_native fork.
//
// Layout follows the Flutter plugin convention:
//   ios/paddle_ocr_native/Package.swift
//   ios/paddle_ocr_native/Sources/paddle_ocr_native/      (Swift + resources)
//   ios/paddle_ocr_native/Sources/paddle_ocr_native_objc/ (ObjC++ + C++ sources)
//
// SwiftPM does not allow mixed-language targets, so the Swift engine/bridge and
// the OpenCV / ONNX Runtime / Clipper Objective-C++ bridges are separate targets.
// The Swift target sees the bridge headers through `import paddle_ocr_native_objc`
// (guarded by `#if SWIFT_PACKAGE` so CocoaPods keeps compiling the same sources).
//
// CocoaPods-only dependencies still unresolved for SwiftPM:
//   - onnxruntime-objc (~> 1.24): host `ios/vendor/onnxruntime-objc` pod plus the
//     fetched `ios/vendor/onnxruntime-c` xcframework. The plugin does not vendor
//     that xcframework or an SPM package, and ORTProfilingBridge.mm also includes
//     private ORT headers (`ort_session_internal.h`, `cxx_api.h`, `error_utils.h`).
//   - OpenCV (~> 4.3.0): binary CocoaPod from trunk with no SwiftPM package or
//     vendored xcframework in this repository.
// Both are supplied by the host app's ios/Podfile while
// `flutter.config.enable-swift-package-manager` stays false in pubspec.yaml.
// Do not flip that switch on until equivalent SwiftPM packages/binary targets
// exist and an iOS build is verified on macOS/CI.

let package = Package(
    name: "paddle_ocr_native",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .library(name: "paddle-ocr-native", targets: ["paddle_ocr_native"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/jpsim/Yams.git", from: "5.0.0"),
    ],
    targets: [
        .target(
            name: "paddle_ocr_native",
            dependencies: [
                "paddle_ocr_native_objc",
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "Yams", package: "Yams"),
            ],
            path: "Sources/paddle_ocr_native",
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .target(
            name: "paddle_ocr_native_objc",
            path: "Sources/paddle_ocr_native_objc",
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("include/paddle_ocr_native_objc"),
                .headerSearchPath("ThirdParty/Clipper1")
            ],
            linkerSettings: [
                .linkedLibrary("c++")
            ]
        ),
    ],
    cxxLanguageStandard: .cxx17
)
