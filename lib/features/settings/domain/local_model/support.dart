import 'dart:ffi';

/// Whether the on-device native library can run on this OS/ABI pair.
///
/// Must stay in sync with `pkgs/llama_native/cargokit/build_tool/lib/src/target.dart`:
/// a platform/architecture with no cargokit target has no Rust cdylib to load,
/// so offering the model picker there would only fail at load time.
bool supportsLocalInferenceOn({
  required String operatingSystem,
  required Abi abi,
}) {
  return switch (operatingSystem) {
    'android' =>
      abi == Abi.androidArm ||
          abi == Abi.androidArm64 ||
          abi == Abi.androidIA32 ||
          abi == Abi.androidX64,
    'ios' => abi == Abi.iosArm64 || abi == Abi.iosX64,
    'macos' => abi == Abi.macosArm64 || abi == Abi.macosX64,
    'windows' => abi == Abi.windowsX64,
    'linux' => abi == Abi.linuxX64 || abi == Abi.linuxArm64,
    _ => false,
  };
}

/// Reports whether this process has a native llama runtime to load.
abstract interface class LocalModelPlatformProbe {
  bool get supportsLocalInference;
}
