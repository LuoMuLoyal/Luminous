import 'dart:io';

import '../support.dart';

/// 低频稳定叙事(explanation/、product/)只要求携带 `generated.at`,不做 90 天
/// 陈旧告警(它们按设计只减不增)。`status: deprecated` 标记仍会被报告。
const List<String> stalenessExemptPatterns = [
  'docs/explanation/**',
  'docs/product/**',
];

/// Days after which a doc whose `generated.at` has not moved is considered
/// stale. OKF prefers an explicit `stale_after`; this threshold is the
/// fallback for concepts that declare none (§5.5: do not invent a date).
const int staleDocThresholdDays = 90;

// --- Glob matching -------------------------------------------------------
// `*` matches a single path segment; `**` matches multiple segments.
// Used by the front-matter / active-doc pattern lists below.

bool _matchesPattern(String path, String pattern) {
  final normalizedPath = path.replaceAll('\\', '/');
  final normalizedPattern = pattern.replaceAll('\\', '/');
  final regex = _globToRegExp(normalizedPattern);
  return regex.hasMatch(normalizedPath);
}

RegExp _globToRegExp(String pattern) {
  final buffer = StringBuffer('^');
  for (var i = 0; i < pattern.length; i += 1) {
    final char = pattern[i];
    if (char == '*') {
      final isDoubleStar = i + 1 < pattern.length && pattern[i + 1] == '*';
      if (isDoubleStar) {
        buffer.write('.*');
        i += 1;
      } else {
        buffer.write('[^/]*');
      }
      continue;
    }

    if (r'\.[]{}()+-?^$|'.contains(char)) {
      buffer.write('\\$char');
    } else {
      buffer.write(char);
    }
  }
  buffer.write(r'$');
  return RegExp(buffer.toString());
}

// --- Front-matter & freshness -----------------------------------------

/// Parses a leading YAML front-matter block (Obsidian-compatible).
///
/// One level of nesting is supported and flattened to `parent.child`, because
/// the OKF trust and lifecycle families are mappings of their own:
/// `generated.by`, `generated.at`, `verified[].at`. Deeper nesting is not
/// needed by any rule here and is left alone rather than half-parsed.
Map<String, String> parseFrontMatter(String content) {
  final match = RegExp(r'^---\r?\n([\s\S]*?)\r?\n---\r?\n').firstMatch(content);
  if (match == null) {
    return const {};
  }
  final result = <String, String>{};
  String? nestedParent;
  for (final line in match.group(1)!.split(RegExp(r'\r?\n'))) {
    if (line.trim().isEmpty) {
      continue;
    }
    final indented = line.startsWith(' ') || line.startsWith('\t');
    final kv = RegExp(r'^\s*([a-zA-Z][\w-]*):\s*(.*)$').firstMatch(line);
    if (kv == null) {
      continue;
    }
    final key = kv.group(1)!;
    final value = kv.group(2)!.trim();
    if (!indented) {
      nestedParent = value.isEmpty ? key : null;
      result[key] = value;
      continue;
    }
    if (nestedParent != null) {
      result['$nestedParent.$key'] = value;
    }
  }
  return result;
}

class DocFreshnessReport {
  const DocFreshnessReport({
    required this.staleConcepts,
    required this.deprecatedNotArchived,
  });

  /// Concepts that need a re-read: `stale_after` has passed, or (when the
  /// concept declares none) `generated.at` is older than
  /// [staleDocThresholdDays] — review or archive.
  final List<String> staleConcepts;

  /// Concepts explicitly marked `status: deprecated` but still on the active
  /// tree — they should move to `docs/archive/`.
  final List<String> deprecatedNotArchived;

  bool get hasWarnings =>
      staleConcepts.isNotEmpty || deprecatedNotArchived.isNotEmpty;
}

/// Analyzes doc freshness from front-matter. [contentByPath] maps a display
/// path (e.g. `docs/TODO.md`) to file content.
///
/// OKF §5.5 makes `stale_after` the normative freshness signal; a concept that
/// declares none falls back to the age of `generated.at`. `status: draft` and
/// `status: deprecated` are skipped by the age rule — a draft is not expected
/// to be current, and a deprecated concept is already flagged for archiving.
DocFreshnessReport analyzeDocFreshness({
  required Map<String, String> contentByPath,
  required String today,
  int staleThresholdDays = staleDocThresholdDays,
}) {
  final todayMs = DateTime.parse(today).millisecondsSinceEpoch;
  final staleConcepts = <String>[];
  final deprecated = <String>[];

  contentByPath.forEach((path, content) {
    final frontMatter = parseFrontMatter(content);
    final status = frontMatter['status'];
    if (status == 'deprecated') {
      // A superseded ADR stays on the active tree by design: OKF §5.4 keeps
      // retired concepts in place for links and history. Everywhere else a
      // deprecated concept is content that should have moved to archive/.
      if (!path.startsWith('docs/reference/adr/')) {
        deprecated.add(path);
      }
      return;
    }
    // A draft is knowingly incomplete; aging it would nag about work that has
    // not been declared ready. Anything outside the OKF vocabulary is skipped
    // too — it is not current knowledge (§5.4).
    if (status != null && status != 'stable') {
      return;
    }
    if (stalenessExemptPatterns.any(
      (pattern) => _matchesPattern(path, pattern),
    )) {
      return;
    }

    final staleAfterMs = _parseInstant(frontMatter['stale_after']);
    if (staleAfterMs != null) {
      if (todayMs >= staleAfterMs) {
        staleConcepts.add(path);
      }
      return;
    }

    final generatedMs = _parseInstant(frontMatter['generated.at']);
    if (generatedMs != null &&
        todayMs - generatedMs >
            staleThresholdDays * Duration.millisecondsPerDay) {
      staleConcepts.add(path);
    }
  });

  return DocFreshnessReport(
    staleConcepts: List.unmodifiable(staleConcepts),
    deprecatedNotArchived: List.unmodifiable(deprecated),
  );
}

/// Parses the OKF timestamp forms: a full RFC 3339 date-time, or a date whose
/// meaning is the start of that day in UTC (§5).
int? _parseInstant(String? raw) {
  if (raw == null) {
    return null;
  }
  final value = raw.replaceAll('"', '').replaceAll("'", '').trim();
  if (value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value)?.toUtc().millisecondsSinceEpoch;
}

// --- Verify mode ---------------------------------------------------------

/// Active docs that MUST stay fresh — everything outside the archive and the
/// migration logs. Paths follow the de-numbered layout (explanation/,
/// product/, reference/, howto/, logs/) introduced by the 2026-08-31
/// governance rebuild.
const List<String> activeDocPatterns = [
  'docs/README.md',
  'docs/TODO.md',
  'docs/explanation/**/*.md',
  'docs/product/**/*.md',
  'docs/reference/*.md',
  'docs/reference/adr/*.md',
  'docs/howto/*.md',
  'docs/logs/MigrationLog.md',
];

bool isActiveDoc(String path) =>
    activeDocPatterns.any((pattern) => _matchesPattern(path, pattern));

/// Content docs that MUST carry OKF front-matter (`type` / `status` /
/// `generated`). ADRs are exempt — they keep their conventional bare format.
/// Generated docs (reference/generated/) are exempt — they carry no
/// hand-written metadata.
const List<String> frontMatterRequiredPatterns = [
  'docs/explanation/**/*.md',
  'docs/product/**/*.md',
  'docs/reference/*.md',
  'docs/howto/*.md',
];

bool isFrontMatterRequired(String path) => frontMatterRequiredPatterns.any(
  (pattern) => _matchesPattern(path, pattern),
);

/// The OKF lifecycle vocabulary (§5.4). A status outside this list is not
/// current knowledge: consumers exclude it when they filter for current
/// concepts, so a doc carrying one is reported rather than silently skipped.
const List<String> okfStatuses = ['draft', 'stable', 'deprecated'];

/// Whether [status] keeps a concept in the current corpus. An absent status
/// means `stable` (§5.4).
bool isCurrentStatus(String status) => status == 'stable' || status == 'draft';

/// Concepts that should carry OKF front-matter but do not (or whose required
/// keys are missing).
List<String> findDocsMissingFrontMatter(
  List<String> activeDocs,
  Map<String, String> contentByPath,
) {
  return activeDocs
      .where((path) {
        if (!isFrontMatterRequired(path)) {
          return false;
        }
        final content = contentByPath[path];
        if (content == null) {
          return false;
        }
        final frontMatter = parseFrontMatter(content);
        return frontMatter['type'] == null ||
            frontMatter['status'] == null ||
            frontMatter['generated.by'] == null ||
            frontMatter['generated.at'] == null;
      })
      .toList(growable: false);
}

/// Docs with a standing reader channel (README nav / subdir READMEs) —
/// exempt from the readership check.
const List<String> exemptUnreferencedPatterns = [
  'docs/reference/adr/**',
  'docs/reference/generated/**',
  'docs/howto/**',
  'docs/logs/**',
];

/// Concepts subject to the readership rule: every current concept outside the
/// standing channels (READMEs, ADR/how-to, generated and log trees) must be
/// linked from another doc. Deprecated concepts are exempt — they are on their
/// way out, and the readership check is not what should notice.
/// Selection is path-based — the front-matter `type` plays no part.
List<String> readershipSubjectPaths(
  List<String> activeDocs,
  Map<String, String> contentByPath,
) {
  return activeDocs
      .where((path) {
        if (path.endsWith('/README.md') || path == 'docs/README.md') {
          return false;
        }
        if (exemptUnreferencedPatterns.any(
          (pattern) => _matchesPattern(path, pattern),
        )) {
          return false;
        }
        final content = contentByPath[path];
        if (content == null) {
          return false;
        }
        final status = parseFrontMatter(content)['status'];
        return status == null || isCurrentStatus(status);
      })
      .toList(growable: false);
}

/// Subject docs not linked from any other doc in the vault ([linkedPaths]).
List<String> findUnreferencedActiveDocs({
  required List<String> subjectPaths,
  required Set<String> linkedPaths,
}) {
  return subjectPaths
      .where((path) => !linkedPaths.contains(path))
      .toList(growable: false);
}

/// Feature dirs under `lib/features/*` intentionally exempt from README
/// coverage. Keep this list minimal — document the reason next to each entry.
const List<String> exemptFeaturePatterns = <String>[];

/// Feature dirs under `lib/features/*` without a code-adjacent `README.md`.
///
/// New features must ship with a `lib/features/<dir>/README.md` so their
/// changes are governed. `readmeExists` is injectable so the branch is
/// testable; [exemptions] skips documented exceptions.
List<String> findUncoveredFeatureDirs(
  List<String> featureDirs,
  bool Function(String dir) readmeExists, {
  List<String> exemptions = exemptFeaturePatterns,
}) {
  return featureDirs
      .where((dir) => !exemptions.contains(dir) && !readmeExists(dir))
      .toList(growable: false);
}

/// Collects all markdown files under [docsDir], excluding `.obsidian/`.
List<File> collectMarkdownFiles(Directory docsDir) {
  final files = <File>[];
  for (final entity in docsDir.listSync()) {
    if (entity is Directory) {
      if (entity.path.split(Platform.pathSeparator).last == '.obsidian') {
        continue;
      }
      files.addAll(collectMarkdownFiles(entity));
    } else if (entity is File && entity.path.endsWith('.md')) {
      files.add(entity);
    }
  }
  return files;
}
