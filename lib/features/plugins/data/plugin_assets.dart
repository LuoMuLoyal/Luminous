import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Loads manifest-declared plugin assets from the bundled asset tree.
class PluginAssetLoader {
  const PluginAssetLoader({this.bundle});

  final AssetBundle? bundle;

  AssetBundle get _assets => bundle ?? rootBundle;

  PluginAssetContribution? findAsset(
    PluginDirectoryItem plugin,
    String assetId,
  ) {
    for (final asset in plugin.contributions.assets) {
      if (asset.id == assetId) return asset;
    }
    return null;
  }

  String resolvePath(
    PluginDirectoryItem plugin,
    PluginAssetContribution asset,
  ) {
    final relative = asset.path;
    final backslash = String.fromCharCode(0x5c);
    if (relative.isEmpty ||
        relative.startsWith('/') ||
        relative.startsWith(backslash) ||
        relative.contains(backslash)) {
      throw ArgumentError.value(
        relative,
        'asset.path',
        'plugin asset path must be a relative POSIX path',
      );
    }
    final segments = relative.split('/');
    if (segments.any((segment) => segment.isEmpty || segment == '..')) {
      throw ArgumentError.value(
        relative,
        'asset.path',
        'plugin asset path must not escape the plugin root',
      );
    }
    final root = plugin.path.endsWith('/')
        ? plugin.path.substring(0, plugin.path.length - 1)
        : plugin.path;
    return '$root/$relative';
  }

  Future<Uint8List> loadBytes(
    PluginDirectoryItem plugin,
    String assetId,
  ) async {
    final asset = findAsset(plugin, assetId);
    if (asset == null) {
      throw StateError('Plugin ${plugin.id} declares no asset "$assetId"');
    }
    final data = await _assets.load(resolvePath(plugin, asset));
    // rootBundle can resolve cached assets with a SynchronousFuture; yield
    // once so validation errors always complete this returned Future
    // asynchronously instead of escaping through a synchronous then-callback.
    await Future<void>.value();
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final expected = asset.sha256?.trim().toLowerCase();
    if (expected != null && expected.isNotEmpty) {
      final actual = sha256.convert(bytes).toString();
      if (actual != expected) {
        throw StateError(
          'Plugin ${plugin.id} asset "$assetId" sha256 mismatch '
          '(expected $expected, got $actual)',
        );
      }
    }
    return bytes;
  }

  Future<String> loadText(PluginDirectoryItem plugin, String assetId) async {
    return utf8.decode(await loadBytes(plugin, assetId));
  }
}
