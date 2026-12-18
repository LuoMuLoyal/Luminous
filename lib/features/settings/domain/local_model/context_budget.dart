import 'package:luminous/features/settings/domain/local_model/catalog.dart';

/// Context window cap for devices with at least 6 GB RAM (or unknown RAM).
const int localModelDefaultContextLength = 4096;

/// Smaller context cap for 4 GB devices, where the default KV cache is a
/// meaningful share of the memory left after the model weights.
const int localModelLowMemoryContextLength = 2048;

/// Picks the context window to allocate for [model] on a device with [memoryGb].
///
/// The runtime window is a deliberate cap, not the model's trained maximum:
/// KV memory scales linearly with it, and a 4 GB phone cannot hold a 4K cache
/// next to the weights. Unknown memory keeps the default cap (the same
/// optimistic rule the picker uses when the memory probe fails).
int contextLengthForModel(LocalModel model, {int? memoryGb}) {
  final cap = switch (memoryGb) {
    null => localModelDefaultContextLength,
    <= 4 => localModelLowMemoryContextLength,
    _ => localModelDefaultContextLength,
  };
  return model.contextLength < cap ? model.contextLength : cap;
}
