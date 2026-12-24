import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:luminous/features/settings/domain/local_model/support.dart';

/// Platform/ABI implementation of [LocalModelPlatformProbe].
final class PlatformLocalModelProbe implements LocalModelPlatformProbe {
  const PlatformLocalModelProbe();

  @override
  bool get supportsLocalInference {
    if (kIsWeb) return false;
    try {
      return supportsLocalInferenceOn(
        operatingSystem: Platform.operatingSystem,
        abi: Abi.current().toString(),
      );
    } on Object {
      return false;
    }
  }
}
