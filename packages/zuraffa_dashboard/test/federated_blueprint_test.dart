import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The ZFA019 blueprint, pinned statically so a release cannot regress it:
/// endorsements agree with the packages on disk, the family is one version,
/// no member commits dependency overrides, the module disposes its platform,
/// and the launch CI is the SHA-pinned reusable caller plus the mutation gate.
///
/// The live prover is `zfa plugin verify`; this test is the in-repo floor that
/// runs with the ordinary suite on every platform.
void main() {
  final root = _repoRoot();
  final appDir = Directory('${root.path}/packages/zuraffa_dashboard');

  test('every platform implementation on disk is endorsed', () {
    final appPubspec = File('${appDir.path}/pubspec.yaml').readAsStringSync();
    final endorsed = RegExp(r'default_package:\s*(\S+)')
        .allMatches(appPubspec)
        .map((m) => m.group(1)!)
        .toSet();
    final implementations = Directory('${root.path}/packages')
        .listSync()
        .whereType<Directory>()
        .map((dir) => dir.path.split('/').last)
        .where(
          (name) =>
              name.startsWith('zuraffa_dashboard_') &&
              name != 'zuraffa_dashboard_platform_interface',
        )
        .toSet();
    expect(endorsed, implementations);
  });

  test('the federated family is one version and commits no overrides', () {
    final versions = <String?>{};
    final withOverrides = <String>[];
    for (final pubspec in _workspacePubspecs(root)) {
      final text = pubspec.readAsStringSync();
      if (!RegExp(r'^publish_to:\s*.none.', multiLine: true).hasMatch(text)) {
        versions.add(
          RegExp(
            r'^version:\s*(\S+)',
            multiLine: true,
          ).firstMatch(text)?.group(1),
        );
      }
      if (RegExp(r'^dependency_overrides:', multiLine: true).hasMatch(text)) {
        withOverrides.add(pubspec.path);
      }
    }
    expect(versions, hasLength(1), reason: 'members publish in lockstep');
    expect(withOverrides, isEmpty);
  });

  test('the dashboard module disposes its platform contract', () {
    final module = File('${appDir.path}/lib/src/di/dashboard_module.dart')
        .readAsStringSync();
    final stop = RegExp(r'Future<void>\s+stop\s*\(\)[^{]*\{([\s\S]*?)\n  \}')
        .firstMatch(module)
        ?.group(1);
    expect(stop, isNotNull, reason: 'DashboardModule overrides stop()');
    expect(stop, contains('dispose('));
  });

  test('the launch CI is a SHA-pinned reusable caller', () {
    final ci = File('${root.path}/.github/workflows/ci.yml').readAsStringSync();
    expect(ci, contains('permissions:'));
    expect(ci, contains('contents: read'));
    expect(
      ci,
      matches(
        RegExp(
          r'arrrrny/zuraffa_ci/\.github/workflows/'
          r'reusable-federated-plugin\.yml@[0-9a-f]{40}',
        ),
      ),
    );
    for (final match in RegExp(r'uses:\s*([^\s#]+)').allMatches(ci)) {
      expect(
        match.group(1),
        matches(RegExp(r'@[0-9a-f]{40}$')),
        reason: 'every Action is SHA-pinned',
      );
    }
  });

  test('the mutation gate is wired', () {
    final mutation = File('${root.path}/.github/workflows/mutation.yml')
        .readAsStringSync();
    expect(
      mutation,
      matches(
        RegExp(
          r'arrrrny/zuraffa_mutation_gate/\.github/workflows/'
          r'reusable-mutation\.yml@[0-9a-f]{40}',
        ),
      ),
    );
    expect(mutation, contains('mode: diff'));
    expect(mutation, contains('auto-scope: true'));
    expect(mutation, contains('auto-workspace: true'));
  });

  test('the local gate exists', () {
    expect(File('${root.path}/scripts/local_ci.sh').existsSync(), isTrue);
  });
}

/// The checkout root: the nearest ancestor carrying the launch CI.
Directory _repoRoot() {
  var dir = Directory.current.absolute;
  while (true) {
    if (File('${dir.path}/.github/workflows/ci.yml').existsSync()) return dir;
    final parent = dir.parent;
    if (parent.path == dir.path) {
      fail('no repository root above ${Directory.current.path}');
    }
    dir = parent;
  }
}

/// Every pubspec the workspace resolves: the root and its members.
List<File> _workspacePubspecs(Directory root) {
  final rootPubspec = File('${root.path}/pubspec.yaml');
  final text = rootPubspec.readAsStringSync();
  final members = RegExp(
    r'^\s{2}-\s*(\S+)\s*$',
    multiLine: true,
  ).allMatches(text).map((m) => m.group(1)!);
  return [
    rootPubspec,
    for (final member in members) File('${root.path}/$member/pubspec.yaml'),
  ];
}
