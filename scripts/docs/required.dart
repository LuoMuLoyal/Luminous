/// `dart run scripts/docs/required.dart` — fail when behaviour-carrying code
/// changed without a docs change in the same work.
///
/// The rule is deliberately coarse: it does not decide whether a line is
/// user-visible. It asks one question — did this change touch code under a
/// watched prefix, and did it also touch `docs/**` or a feature README? — and
/// gives two explicit escape hatches for the cases where the answer is
/// "it shouldn't have to".
///
/// Usage:
///   dart run scripts/docs/required.dart --base=origin/main
///   DOCS_EXEMPT=1 dart run scripts/docs/required.dart
library;

import 'dart:io';

import '../support.dart';
import 'governance.dart';

Future<void> main(List<String> args) async {
  // `dc` is unused here but keeps the same tool-context contract as verify.dart.
  ToolContext.fromScript(Platform.script);
  final explicitBase = args
      .where((a) => a.startsWith('--base='))
      .map((a) => a.substring('--base='.length))
      .firstOrNull;

  final base = _resolveBase(explicitBase);
  if (base == null) {
    stderr.writeln(
      'docs-required: no base ref found (git history unavailable).',
    );
    exitCode = 1;
    return;
  }

  final changed = <String>{
    ..._gitLines('diff --name-only $base...HEAD'),
    ..._gitLines('diff --name-only HEAD'),
    ..._gitLines('ls-files --others --exclude-standard'),
  }.toList();

  final diffText = [
    _git('diff $base...HEAD'),
    _git('diff HEAD'),
    for (final f in changed)
      if (RegExp(r'\.(md|dart|yaml|yml|json|sh)$').hasMatch(f))
        _git('show :$f'),
  ].join('\n');

  final result = evaluateDocsRequired(
    changedFiles: changed,
    diffText: diffText,
    exemptEnv: Platform.environment['DOCS_EXEMPT'] == '1',
  );

  final message = describeDocsRequired(result);
  if (result.ok) {
    stdout.writeln(message);
    return;
  }
  stderr.writeln(message);
  exitCode = 1;
}

/// First ref that resolves, so the check works on a fresh clone too.
String? _resolveBase(String? explicit) {
  final candidates = explicit != null
      ? [explicit]
      : ['origin/main', 'origin/develop', 'main', 'develop', 'HEAD~1'];
  for (final ref in candidates) {
    final probe = Process.runSync('git', ['rev-parse', '--verify', ref]);
    if (probe.exitCode == 0) return ref;
  }
  return null;
}

String _git(String args) {
  final result = Process.runSync('git', args.split(' '), runInShell: false);
  return result.exitCode == 0 ? result.stdout as String : '';
}

List<String> _gitLines(String args) => _git(
  args,
).split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
