// Component export: crop a page's blocks by key, exactly.
//
// ## Why not pixel analysis
//
// The old `crop_components.py` guessed component bounds from a full-page
// capture: sample the background colour, find connected components, drop blocks
// touching the frame, name each one with OCR. Every step is a heuristic, and any
// UI change meant re-running capture + OCR + manual review.
//
// Flutter already knows each widget's bounds. Wrap the target in a
// `RepaintBoundary` and `matchesGoldenFile` captures exactly that region — no
// guessing and no OCR names.
//
// ## Why `RepaintBoundary` belongs in production code
//
// It is not only for capture: it isolates that subtree into its own layer, so
// the rest of the page repainting does not repaint it. The repository already
// does this (`record/.../components.dart` for a line chart,
// `review/.../components.dart` for a trend chart) because repainting large
// static content is a real source of jank. This keeps the same shape; the
// capture ability is a side benefit.

import 'package:flutter/widgets.dart';

/// A component that can be captured: its key sets the output path, its bounds
/// set the image size.
@immutable
class ComponentCapture {
  const ComponentCapture({
    required this.key,
    required this.name,
    this.note,
    this.only,
  });

  /// The key on the `RepaintBoundary` in source.
  final Key key;

  /// Output file name, without extension, kebab-case.
  ///
  /// Separate from [key]: the key is a locator inside the code and may carry
  /// implementation detail, while the output name has to stay stable because
  /// pages reference it.
  final String name;

  /// One line for the MANIFEST.
  final String? note;

  /// Restrict the export to one route; null means every page in the catalog.
  final String? only;

  @override
  String toString() => 'ComponentCapture(${key.toString()} -> $name)';
}

/// Marks a component as exportable.
///
/// Usage:
///
/// ```dart
/// Exportable(
///   capture: const ComponentCapture(
///     key: Key('component:medicine-home-search-bar'),
///     name: 'home-search-bar',
///   ),
///   child: SafetyCard(...),
/// )
/// ```
///
/// Wrapping rather than letting each component decide: a component should not
/// know that capture exists, and a component that genuinely needs paint
/// isolation can still use [RepaintBoundary] on its own. The call site decides
/// both.
class Exportable extends StatelessWidget {
  const Exportable({super.key, required this.capture, required this.child});

  final ComponentCapture capture;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: capture.key, child: child);
}
