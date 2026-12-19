import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucent_api/lucent_api.dart' show TrailResponse;
import 'package:luminous/core/network/client/client_providers.dart';

/// Loads the authenticated activity trail for [recordId] from Lucent.
///
/// Lives in the composition root so the presentation layer does not import
/// `core/network` directly; the generated client returns null data only on
/// malformed responses, and a missing trail/record is already mapped to a
/// failure by the API layer.
final importedTrailProvider = FutureProvider.autoDispose
    .family<TrailResponse?, String>((ref, recordId) async {
      final response = await ref
          .watch(lucentClientProvider)
          .trails
          .getTrail(recordId: recordId);
      return response.data;
    });
