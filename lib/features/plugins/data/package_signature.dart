import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';

/// Result of verifying an external executable plugin package signature.
enum PluginSignatureVerification {
  valid,
  unsupportedAlgorithm,
  untrustedKey,
  invalidSignature,
}

/// Ed25519 package signature verifier for external executable plugins.
class PluginSignatureVerifier {
  PluginSignatureVerifier({Map<String, List<int>>? trustedKeys})
    : trustedKeys = Map<String, List<int>>.unmodifiable(
        trustedKeys ?? const <String, List<int>>{},
      );

  /// Parses `keyId:base64PublicKey,keyId2:base64PublicKey` configuration.
  factory PluginSignatureVerifier.fromCompactString(String raw) {
    final keys = <String, List<int>>{};
    for (final entry in raw.split(',')) {
      final trimmed = entry.trim();
      if (trimmed.isEmpty) continue;
      final colon = trimmed.indexOf(':');
      if (colon <= 0 || colon == trimmed.length - 1) continue;
      final keyId = trimmed.substring(0, colon).trim();
      final encoded = trimmed.substring(colon + 1).trim();
      if (keyId.isEmpty || encoded.isEmpty) continue;
      try {
        final bytes = base64Decode(encoded);
        if (bytes.length == 32) keys[keyId] = List<int>.unmodifiable(bytes);
      } on FormatException {
        // Ignore malformed trust entries rather than weakening the policy.
      }
    }
    return PluginSignatureVerifier(trustedKeys: keys);
  }

  final Map<String, List<int>> trustedKeys;

  Future<PluginSignatureVerification> verify({
    required PluginDirectoryItem directory,
    required Map<String, String> assets,
    required ExternalPluginExecutable executable,
  }) async {
    if (executable.signatureAlgorithm != 'ed25519') {
      return PluginSignatureVerification.unsupportedAlgorithm;
    }
    final keyBytes = trustedKeys[executable.signatureKeyId];
    if (keyBytes == null) {
      return PluginSignatureVerification.untrustedKey;
    }
    final List<int> signatureBytes;
    try {
      signatureBytes = base64Decode(executable.signatureValue);
    } on FormatException {
      return PluginSignatureVerification.invalidSignature;
    }
    if (signatureBytes.length != 64) {
      return PluginSignatureVerification.invalidSignature;
    }
    final payload = utf8.encode(
      canonicalPluginPackagePayload(
        directory: directory,
        assets: assets,
        executable: executable,
      ),
    );
    try {
      final valid = await Ed25519().verify(
        payload,
        signature: Signature(
          signatureBytes,
          publicKey: SimplePublicKey(keyBytes, type: KeyPairType.ed25519),
        ),
      );
      return valid
          ? PluginSignatureVerification.valid
          : PluginSignatureVerification.invalidSignature;
    } on Object {
      return PluginSignatureVerification.invalidSignature;
    }
  }
}

/// Stable canonical payload signed by an external executable plugin author.
///
/// The signature value itself is excluded; algorithm, key id, manifest,
/// declared assets and executable source are all bound by the signature.
String canonicalPluginPackagePayload({
  required PluginDirectoryItem directory,
  required Map<String, String> assets,
  required ExternalPluginExecutable executable,
}) {
  final payload = <String, Object?>{
    'manifest': directory.toJson(),
    'assets': <String, String>{
      for (final key in assets.keys.toList()..sort()) key: assets[key]!,
    },
    'executable': <String, Object?>{
      'runtime': executable.runtime.name,
      'entrypoint': executable.entrypoint,
      'source': executable.source,
      'signatureAlgorithm': executable.signatureAlgorithm,
      'signatureKeyId': executable.signatureKeyId,
    },
  };
  return jsonEncode(_canonicalize(payload));
}

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final entries = value.entries.toList()
      ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));
    return <String, Object?>{
      for (final entry in entries)
        entry.key.toString(): _canonicalize(entry.value),
    };
  }
  if (value is List) {
    return <Object?>[for (final item in value) _canonicalize(item)];
  }
  return value;
}
