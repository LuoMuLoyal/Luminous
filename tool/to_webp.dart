/// Converts a directory tree of PNG images to WebP, mirroring the structure.
///
/// General-purpose: it knows nothing about screenshots, Luminous, or any other
/// caller. Every input is a flag, so the same script serves a screenshot set, a
/// blog's figures, or a one-off batch.
///
/// ## Usage
///
///     dart run tool/to_webp.dart --src <dir> --dst <dir> [options]
///
/// | Flag | Default | Meaning |
/// | --- | --- | --- |
/// | `--src` | *(required)* | Directory to read PNGs from, recursively |
/// | `--dst` | *(required)* | Directory to write WebPs into, same relative paths |
/// | `--max-width` | `1000` | Downscale to this width; never upscales |
/// | `--max-height` | *(none)* | Downscale to this height as well, keeping aspect |
/// | `--quality` | `80` | WebP quality, 1–100 |
/// | `--effort` | `6` | Encoder effort, 0–6 (higher is slower and smaller) |
/// | `--lossless` | off | Lossless WebP; `--quality` then means effort-ish compression |
/// | `--overwrite` | off | Rewrite files the destination already has, newer than the source |
/// | `--dry-run` | off | Print what would happen and write nothing |
/// | `--sharp` | `$SHARP_PATH` | Path to the `sharp` package, when it is not resolvable |
///
/// ## Why an external encoder
///
/// Dart has no mature WebP encoder. `sharp` (libvips) is the dependable one and
/// is already present in the workspace this belongs to, so the script drives it
/// in one batch process rather than one process per image.
///
/// ## Why resize defaults to 1000 px
///
/// Device-pixel-ratio rasters spend most of their pixels on detail the reader
/// never sees at the size a page displays them. Below about q78 flat panels show
/// ringing around text, which is what most UI captures are made of.
///
library;

import 'dart:convert';
import 'dart:io';

const String _sharpPathEnv = 'SHARP_PATH';

Future<void> main(List<String> args) async {
  final _Options options;
  try {
    options = _Options.parse(args);
  } on _UsageException catch (error) {
    stderr
      ..writeln(error.message)
      ..writeln()
      ..writeln(_Options.usage);
    exitCode = 64; // EX_USAGE
    return;
  }

  if (options.help) {
    stdout.writeln(_Options.usage);
    return;
  }

  final srcRoot = Directory(options.src);
  if (!srcRoot.existsSync()) {
    stderr.writeln('--src does not exist: ${options.src}');
    exitCode = 66; // EX_NOINPUT
    return;
  }

  final pngs =
      srcRoot
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith('.png'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  if (pngs.isEmpty) {
    stderr.writeln('no PNG files under ${options.src}');
    exitCode = 66;
    return;
  }

  // Skipping an up-to-date target is the common case when only one capture
  // changed: re-encoding the whole set for that is wasted minutes.
  final jobs = <Map<String, Object>>[];
  var skipped = 0;
  for (final png in pngs) {
    final target = options.targetFor(png, Directory(options.dst));
    if (!options.overwrite) {
      final existing = File(target);
      if (existing.existsSync() &&
          existing.lastModifiedSync().isAfter(png.lastModifiedSync())) {
        skipped += 1;
        continue;
      }
    }
    jobs.add({'src': png.path, 'dst': target});
  }

  if (options.dryRun) {
    for (final job in jobs) {
      stdout.writeln('${job['src']} -> ${job['dst']}');
    }
    stdout.writeln(
      '${jobs.length} to convert, $skipped up to date (dry run, nothing written)',
    );
    return;
  }

  if (jobs.isEmpty) {
    stdout.writeln('nothing to do: $skipped already up to date');
    return;
  }

  final sharpPath = options.sharpPath ?? Platform.environment[_sharpPathEnv];
  if (sharpPath == null) {
    stderr.writeln(
      'sharp not specified. Pass --sharp <path> or set $_sharpPathEnv.',
    );
    exitCode = 69; // EX_UNAVAILABLE
    return;
  }

  final result = await _runSharp(_scriptFor(sharpPath, options, jobs));
  if (result.exitCode != 0) {
    stderr.writeln(result.stderr);
    exitCode = result.exitCode;
    return;
  }

  final tally = _Tally.parse(result.stdout as String);
  final beforeMb = tally.before / 1048576;
  final afterMb = tally.after / 1048576;
  final saved = ((1 - tally.after / tally.before) * 100);
  stdout.writeln(
    '${tally.count} files: ${beforeMb.toStringAsFixed(1)} MB -> '
    '${afterMb.toStringAsFixed(1)} MB (-${saved.toStringAsFixed(0)}%)'
    '${skipped > 0 ? ' ($skipped up to date)' : ''}',
  );
}

/// Builds the Node script that does the encoding.
///
/// Kept separate from the encoder call so the generated program can be
/// inspected without a filesystem: options are interpolated into JS, and a
/// quoting bug there would stay silent until someone hit a path with a quote.
String _scriptFor(
  String sharpPath,
  _Options options,
  List<Map<String, Object>> jobs,
) {
  final resize = StringBuffer('{ withoutEnlargement: true');
  if (options.maxWidth != null) resize.write(', width: ${options.maxWidth}');
  if (options.maxHeight != null) resize.write(', height: ${options.maxHeight}');
  resize.write(' }');

  final webp = StringBuffer('{ effort: ${options.effort}');
  if (options.lossless) {
    webp.write(', lossless: true');
    if (options.quality != null) webp.write(', quality: ${options.quality}');
  } else {
    webp.write(', quality: ${options.quality}');
  }
  webp.write(' }');

  final jobsJs = jobs
      .map(
        (job) =>
            '{src:${_js(job['src']! as String)},'
            'dst:${_js(job['dst']! as String)}}',
      )
      .join(',');

  return '''
const sharp = require(${_js(sharpPath)});
const jobs = [$jobsJs];
const fs = require('fs'), path = require('path');
(async () => {
  let before = 0, after = 0;
  for (const job of jobs) {
    fs.mkdirSync(path.dirname(job.dst), { recursive: true });
    const buf = await sharp(job.src).resize($resize).webp($webp).toBuffer();
    fs.writeFileSync(job.dst, buf);
    before += fs.statSync(job.src).size;
    after += buf.length;
  }
  console.log(JSON.stringify({ before, after, count: jobs.length }));
})().catch((e) => { console.error(String(e)); process.exit(1); });
''';
}

Future<ProcessResult> _runSharp(String script) async {
  final tmp = File(
    '${Directory.systemTemp.path}/to_webp_'
    '${DateTime.now().microsecondsSinceEpoch}.js',
  )..writeAsStringSync(script);
  try {
    return await Process.run('node', [tmp.path]);
  } finally {
    if (tmp.existsSync()) tmp.deleteSync();
  }
}

/// Quotes a string for a JS single-quoted literal.
String _js(String value) =>
    "'${value.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";

class _Tally {
  const _Tally({
    required this.before,
    required this.after,
    required this.count,
  });

  final int before;
  final int after;
  final int count;

  /// The encoder prints one JSON line on success.
  static _Tally parse(String stdoutText) {
    final line = stdoutText.trim().split('\n').last;
    final decoded = jsonDecode(line) as Map<String, Object?>;
    return _Tally(
      before: decoded['before']! as int,
      after: decoded['after']! as int,
      count: decoded['count']! as int,
    );
  }
}

class _UsageException implements Exception {
  _UsageException(this.message);

  final String message;
}

class _Options {
  _Options({
    required this.src,
    required this.dst,
    this.maxWidth,
    this.maxHeight,
    this.quality,
    this.effort = 6,
    this.lossless = false,
    this.overwrite = false,
    this.dryRun = false,
    this.help = false,
    this.sharpPath,
  });

  final String src;
  final String dst;
  final int? maxWidth;
  final int? maxHeight;
  final int? quality;
  final int effort;
  final bool lossless;
  final bool overwrite;
  final bool dryRun;
  final bool help;
  final String? sharpPath;

  /// `dst/<relative path of src file>.webp`.
  String targetFor(File png, Directory dstRoot) {
    final relative = png.path
        .substring(src.length)
        .replaceFirst(RegExp(r'^[\\/]+'), '')
        .replaceFirst(RegExp(r'\.png$', caseSensitive: false), '.webp');
    return '${dstRoot.path}${Platform.pathSeparator}$relative';
  }

  static const String usage =
      '''
Usage: dart run tool/to_webp.dart --src <dir> --dst <dir> [options]

  --src <dir>         Directory to read PNGs from, recursively   (required)
  --dst <dir>         Directory to write WebPs into, same tree   (required)
  --max-width <px>    Downscale to this width                    (default 1000)
  --max-height <px>   Downscale to this height, keeps aspect     (default none)
  --quality <1-100>   WebP quality                               (default 80)
  --effort <0-6>      Encoder effort                             (default 6)
  --lossless          Lossless WebP instead of lossy
  --overwrite         Re-encode even when the target is newer
  --dry-run           Print the plan, write nothing
  --sharp <path>      Path to the sharp package ($_sharpPathEnv also read)
  -h, --help          Show this message''';

  /// Parses flags. A missing `--src`/`--dst` is a usage error, not a crash.
  static _Options parse(List<String> args) {
    String? src;
    String? dst;
    int? maxWidth = 1000;
    int? maxHeight;
    int? quality = 80;
    var effort = 6;
    var lossless = false;
    var overwrite = false;
    var dryRun = false;
    var help = false;
    String? sharp;

    for (var i = 0; i < args.length; i += 1) {
      final flag = args[i];
      String value() {
        if (i + 1 >= args.length) {
          throw _UsageException('$flag needs a value');
        }
        i += 1;
        return args[i];
      }

      int number(String label, {required int min, required int max}) {
        final raw = value();
        final parsed = int.tryParse(raw);
        if (parsed == null || parsed < min || parsed > max) {
          throw _UsageException(
            '$label must be an integer $min–$max, got "$raw"',
          );
        }
        return parsed;
      }

      switch (flag) {
        case '--src':
          src = value();
        case '--dst':
          dst = value();
        case '--max-width':
          maxWidth = number('--max-width', min: 1, max: 100000);
        case '--max-height':
          maxHeight = number('--max-height', min: 1, max: 100000);
        case '--quality':
          quality = number('--quality', min: 1, max: 100);
        case '--effort':
          effort = number('--effort', min: 0, max: 6);
        case '--lossless':
          lossless = true;
        case '--overwrite':
          overwrite = true;
        case '--dry-run':
          dryRun = true;
        case '--sharp':
          sharp = value();
        case '-h' || '--help':
          help = true;
        default:
          throw _UsageException('unknown argument: $flag');
      }
    }

    if (!help && (src == null || dst == null)) {
      throw _UsageException('--src and --dst are required');
    }

    return _Options(
      src: src ?? '',
      dst: dst ?? '',
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      quality: quality,
      effort: effort,
      lossless: lossless,
      overwrite: overwrite,
      dryRun: dryRun,
      help: help,
      sharpPath: sharp,
    );
  }
}
