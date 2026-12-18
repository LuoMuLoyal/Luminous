import 'dart:ffi';

import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/settings/domain/local_model/catalog.dart';
import 'package:luminous/features/settings/domain/local_model/context_budget.dart';
import 'package:luminous/features/settings/domain/local_model/support.dart';

const _model = LocalModel(
  id: 'model',
  name: 'Model',
  fileName: 'model.gguf',
  downloadUrl: 'https://example.invalid/model.gguf',
  sha256: '0000000000000000000000000000000000000000000000000000000000000000',
  sizeBytes: 1024,
  contextLength: 32768,
  minDeviceMemoryGb: 4,
  note: '',
);

void main() {
  group('supportsLocalInferenceOn', () {
    test('accepts cargokit Android and desktop targets', () {
      expect(
        supportsLocalInferenceOn(
          operatingSystem: 'android',
          abi: Abi.androidArm64,
        ),
        isTrue,
      );
      expect(
        supportsLocalInferenceOn(
          operatingSystem: 'windows',
          abi: Abi.windowsX64,
        ),
        isTrue,
      );
      expect(
        supportsLocalInferenceOn(operatingSystem: 'macos', abi: Abi.macosArm64),
        isTrue,
      );
      expect(
        supportsLocalInferenceOn(operatingSystem: 'linux', abi: Abi.linuxX64),
        isTrue,
      );
    });

    test('rejects unknown ABIs and unsupported operating systems', () {
      expect(
        supportsLocalInferenceOn(
          operatingSystem: 'android',
          abi: Abi.androidRiscv64,
        ),
        isFalse,
      );
      expect(
        supportsLocalInferenceOn(
          operatingSystem: 'windows',
          abi: Abi.windowsArm64,
        ),
        isFalse,
      );
      expect(
        supportsLocalInferenceOn(
          operatingSystem: 'fuchsia',
          abi: Abi.fuchsiaX64,
        ),
        isFalse,
      );
      expect(
        supportsLocalInferenceOn(operatingSystem: 'ios', abi: Abi.iosArm),
        isFalse,
      );
    });
  });

  group('contextLengthForModel', () {
    test('uses a smaller window on 4 GB devices', () {
      expect(contextLengthForModel(_model, memoryGb: 4), 2048);
    });

    test('uses the default cap on 6+ GB and unknown memory', () {
      expect(contextLengthForModel(_model, memoryGb: 6), 4096);
      expect(contextLengthForModel(_model, memoryGb: 12), 4096);
      expect(contextLengthForModel(_model), 4096);
    });

    test('never allocates more than the model trained for', () {
      const small = LocalModel(
        id: 'small',
        name: 'Small',
        fileName: 'small.gguf',
        downloadUrl: 'https://example.invalid/small.gguf',
        sha256:
            '0000000000000000000000000000000000000000000000000000000000000000',
        sizeBytes: 1024,
        contextLength: 1024,
        minDeviceMemoryGb: 4,
        note: '',
      );
      expect(contextLengthForModel(small, memoryGb: 12), 1024);
      expect(contextLengthForModel(small, memoryGb: 4), 1024);
    });
  });
}
