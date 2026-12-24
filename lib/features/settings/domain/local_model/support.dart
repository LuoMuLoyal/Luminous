/// Whether the on-device native library can run on this OS/ABI pair.
///
/// [abi] is the `dart:ffi` ABI name (`Abi.current().toString()`), for example
/// `android_arm64`. Domain stays free of `dart:ffi` so the same rule can be
/// compiled for Flutter Web / the HarmonyOS shell, where that library is absent.
///
/// Must stay in sync with `pkgs/llama_native/cargokit/build_tool/lib/src/target.dart`:
/// a platform/architecture with no cargokit target has no Rust cdylib to load,
/// so offering the model picker there would only fail at load time.
bool supportsLocalInferenceOn({
  required String operatingSystem,
  required String abi,
}) {
  return switch (operatingSystem) {
    'android' =>
      abi == 'android_arm' ||
          abi == 'android_arm64' ||
          abi == 'android_ia32' ||
          abi == 'android_x64',
    'ios' => abi == 'ios_arm64' || abi == 'ios_x64',
    'macos' => abi == 'macos_arm64' || abi == 'macos_x64',
    'windows' => abi == 'windows_x64',
    'linux' => abi == 'linux_x64' || abi == 'linux_arm64',
    _ => false,
  };
}

/// Reports whether this process has a native llama runtime to load.
abstract interface class LocalModelPlatformProbe {
  bool get supportsLocalInference;
}
