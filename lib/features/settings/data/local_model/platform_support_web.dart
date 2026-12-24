import 'package:luminous/features/settings/domain/local_model/support.dart';

/// Web / HarmonyOS shell stub: there is no native llama runtime to load.
final class PlatformLocalModelProbe implements LocalModelPlatformProbe {
  const PlatformLocalModelProbe();

  @override
  bool get supportsLocalInference => false;
}
