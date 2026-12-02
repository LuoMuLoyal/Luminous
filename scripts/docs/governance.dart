/// Documentation governance checks for Luminous — pure functions, no I/O.
///
/// Companion to `verify.dart`: the checks here audit surfaces that are not the
/// docs tree itself — ownership routing, the ADR index, and the link between a
/// code change and a docs change. Each one guards a failure mode that is
/// silent: nothing breaks, the protection is simply absent.
library;

/// A CODEOWNERS rule that points at a path that does not exist is silently
/// dead — GitHub keeps routing those files to the last matching rule (usually
/// the `*` catch-all), so the protection looks present and is not. This is the
/// documented failure mode when a repository is moved into a monorepo
/// subdirectory: the copied file keeps the pre-move paths.
class CodeOwnersRule {
  const CodeOwnersRule(this.pattern, this.owners);

  final String pattern;
  final String owners;
}

List<CodeOwnersRule> parseCodeOwners(String content) {
  final rules = <CodeOwnersRule>[];
  for (final raw in content.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 2) continue;
    rules.add(CodeOwnersRule(parts.first, parts.skip(1).join(' ')));
  }
  return rules;
}

/// Globs, negations and the catch-all cannot be existence-checked.
bool _isCheckablePattern(String pattern) {
  if (pattern == '*' || pattern.startsWith('!')) return false;
  return !RegExp(r'[*?\[\]]').hasMatch(pattern);
}

String codeOwnersPath(String pattern) =>
    pattern.replaceFirst(RegExp(r'^/'), '').replaceFirst(RegExp(r'/$'), '');

/// Problems in a CODEOWNERS file: dead paths, and optionally the absence of any
/// `docs/` rule.
///
/// [pathExists] takes a repo-relative path so the branch is testable.
List<String> findCodeOwnersProblems(
  String content, {
  required bool Function(String relativePath) pathExists,
  bool requireDocsOwnership = false,
}) {
  final problems = <String>[];
  final rules = parseCodeOwners(content);

  for (final rule in rules) {
    if (!_isCheckablePattern(rule.pattern)) continue;
    final rel = codeOwnersPath(rule.pattern);
    if (rel.isEmpty) continue;
    if (!pathExists(rel)) {
      problems.add(
        '.github/CODEOWNERS: rule "${rule.pattern}" points at a path that does '
        'not exist — the rule is silently dead',
      );
    }
  }

  if (requireDocsOwnership) {
    final hasDocsRule = rules.any((rule) {
      final rel = codeOwnersPath(rule.pattern);
      return rel == 'docs' || rel.startsWith('docs/');
    });
    if (!hasDocsRule) {
      problems.add(
        '.github/CODEOWNERS: no rule covers docs/ — documentation changes route '
        'to the default owner only',
      );
    }
  }

  return problems;
}

final _adrFileRe = RegExp(r'^(\d{4})-[a-z0-9-]+\.md$');
final _adrIndexLinkRe = RegExp(r'\((\d{4})-[a-z0-9-]+\.md\)');

/// ADRs are edited documents with sequential numbering, so the index is the one
/// place that drifts silently: a new file nobody listed, or an entry pointing at
/// a deleted file. Both directions are checked.
List<String> findAdrIndexProblems(
  List<String> adrFileNames,
  String? indexContent,
) {
  final numbers = adrFileNames
      .map((name) => name.split('/').last)
      .map((name) => _adrFileRe.firstMatch(name)?.group(1))
      .whereType<String>()
      .toList();

  if (indexContent == null) {
    return numbers.isEmpty
        ? const []
        : const [
            'docs/reference/adr/README.md: missing — the ADR index is required',
          ];
  }

  final indexed = _adrIndexLinkRe
      .allMatches(indexContent)
      .map((m) => m.group(1)!)
      .toList();

  final problems = <String>[];
  for (final n in numbers) {
    if (!indexed.contains(n)) {
      problems.add(
        'docs/reference/adr/README.md: ADR-$n has a file but no index entry',
      );
    }
  }
  for (final n in indexed) {
    if (!numbers.contains(n)) {
      problems.add(
        'docs/reference/adr/README.md: index lists ADR-$n but the file is gone',
      );
    }
  }
  return problems;
}

/// Code that changes behaviour must land with a docs change in the same work:
/// per-feature intent lives in the code-adjacent README, and durable facts live
/// under `docs/`. Without this the "update the docs" rule is on the honour
/// system.
const docsRequiredWatchedPrefixes = <String>[
  'lib/features/',
  'lib/core/',
  'lib/app/',
];

const docsExemptMarker = 'docs-exempt:';

bool isDocsRequiredWatched(String path) {
  final p = path.replaceAll(r'\', '/');
  if (!docsRequiredWatchedPrefixes.any(p.startsWith)) return false;
  return !p.endsWith('_test.dart') && !p.endsWith('.g.dart');
}

/// A docs change, or a feature README, satisfies the gate.
bool isDocsUpdate(String path) {
  final p = path.replaceAll(r'\', '/');
  if (p.startsWith('docs/')) return true;
  if (p.endsWith('README.md') && p.startsWith('lib/')) return true;
  return false;
}

enum DocsRequiredReason {
  noWatchedChange,
  docsUpdated,
  exemptMarker,
  exemptEnv,
  docsRequired,
}

class DocsRequiredResult {
  const DocsRequiredResult(this.reason, this.watched);

  final DocsRequiredReason reason;
  final List<String> watched;

  bool get ok => reason != DocsRequiredReason.docsRequired;
}

DocsRequiredResult evaluateDocsRequired({
  required List<String> changedFiles,
  String diffText = '',
  bool exemptEnv = false,
}) {
  final changed = changedFiles.map((f) => f.replaceAll(r'\', '/')).toList();
  final watched = changed.where(isDocsRequiredWatched).toList();
  final docsUpdated = changed.any(isDocsUpdate);

  DocsRequiredReason reason;
  if (watched.isEmpty) {
    reason = DocsRequiredReason.noWatchedChange;
  } else if (docsUpdated) {
    reason = DocsRequiredReason.docsUpdated;
  } else if (diffText.contains(docsExemptMarker)) {
    reason = DocsRequiredReason.exemptMarker;
  } else if (exemptEnv) {
    reason = DocsRequiredReason.exemptEnv;
  } else {
    reason = DocsRequiredReason.docsRequired;
  }

  return DocsRequiredResult(reason, watched);
}

String describeDocsRequired(DocsRequiredResult result) {
  switch (result.reason) {
    case DocsRequiredReason.noWatchedChange:
      return 'docs-required: no behaviour-carrying code touched — '
          'nothing to document.';
    case DocsRequiredReason.docsUpdated:
      return 'docs-required: a docs change is part of this work.';
    case DocsRequiredReason.exemptMarker:
      return 'docs-required: exempted via "$docsExemptMarker" marker.';
    case DocsRequiredReason.exemptEnv:
      return 'docs-required: exempted via DOCS_EXEMPT=1.';
    case DocsRequiredReason.docsRequired:
      final lines = <String>[
        'docs-required: behaviour-carrying code changed without a docs change.',
        ...result.watched.map((f) => '  - $f'),
        '',
        'Fix: update `docs/**` (or the affected lib/features/<feature>/README.md)',
        'in the same change, or add a "$docsExemptMarker <reason>" marker,',
        'or run with DOCS_EXEMPT=1.',
      ];
      return lines.join('\n');
  }
}
