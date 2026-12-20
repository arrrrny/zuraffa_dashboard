// The public-API golden checker.
//
// `api.txt` records a package's public surface: the barrel's export lines,
// one per line, relative to `lib/` (a `#` line is a comment). `--check`
// compares the current barrel against the golden and exits 1 on drift;
// `--write` regenerates it. Keeping the surface in a reviewed file is what
// makes an accidental export (or a dropped one) a CI failure instead of a
// silent API change.
import 'dart:io';

/// Packages whose barrel is pinned by an `api.txt` golden.
const List<String> _goldenPackages = [
  'packages/zuraffa_dashboard',
  'packages/zuraffa_dashboard_platform_interface',
];

/// Matches a local `export 'src/…';` directive and captures the path.
final RegExp _exportPattern = RegExp(r"^export '(src/[^']+)';");

void main(List<String> args) {
  final write = args.contains('--write');
  var failed = false;
  for (final package in _goldenPackages) {
    final name = package.split('/').last;
    final current = _surface('$package/lib/$name.dart');
    final golden = File('$package/api.txt');
    final expected = golden.existsSync()
        ? golden
              .readAsLinesSync()
              .where((line) => line.isNotEmpty && !line.startsWith('#'))
              .toList()
        : const <String>[];
    if (current.join('\n') == expected.join('\n')) {
      stdout.writeln('api ok: $package');
      continue;
    }
    if (write) {
      golden.writeAsStringSync(
        '# Public API surface of package:$name. One export per line.\n'
        '${current.join('\n')}\n',
      );
      stdout.writeln('api written: $package');
      continue;
    }
    failed = true;
    stderr.writeln('api drift: $package');
    for (final line in expected.toSet().difference(current.toSet())) {
      stderr.writeln('  - $line');
    }
    for (final line in current.toSet().difference(expected.toSet())) {
      stderr.writeln('  + $line');
    }
  }
  if (failed) exit(1);
}

/// The barrel's local export paths, in source order.
List<String> _surface(String barrel) => [
  for (final line in File(barrel).readAsLinesSync())
    if (_exportPattern.firstMatch(line) case final match?) match.group(1)!,
];
