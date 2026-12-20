import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every library that declares a `@Zorphy*` archetype must declare exactly
/// one `part '<name>.zorphy.dart';` beside it, the generated part must exist,
/// and every declared `$Spec` must have its concrete sibling in that part.
///
/// This is the `zfa build` parity pin: a new archetype without a part (or a
/// part that no longer emits its class) fails here instead of at a host's
/// first decode.
void main() {
  final lib = Directory('${_packageRoot().path}/lib');
  final sources =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => !file.path.endsWith('.zorphy.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final annotated = <File, List<String>>{};
  final annotation = RegExp(r'@Zorphy\w*');
  final spec = RegExp(r'abstract class \$(\w+)');
  for (final file in sources) {
    final text = file.readAsStringSync();
    final specs = spec.allMatches(text).map((m) => m.group(1)!).toList();
    if (specs.isNotEmpty) annotated[file] = specs;
    if (annotation.hasMatch(text) && specs.isEmpty) {
      throw StateError(
        '${file.path}: a @Zorphy annotation must mark a \$Spec class',
      );
    }
  }

  test('at least one library declares archetypes', () {
    expect(annotated, isNotEmpty);
  });

  for (final entry in annotated.entries) {
    final file = entry.key;
    final stem = file.path.split('/').last.replaceAll('.dart', '');
    final partFile = File('${file.parent.path}/$stem.zorphy.dart');

    test('${file.path} declares its generated part', () {
      expect(
        file.readAsStringSync(),
        contains("part '$stem.zorphy.dart';"),
        reason: 'the library must declare the part it generates',
      );
      expect(
        partFile.existsSync(),
        isTrue,
        reason: 'run `dart run build_runner build` to emit $stem.zorphy.dart',
      );
    });

    for (final name in entry.value) {
      test('$name has its concrete sibling in $stem.zorphy.dart', () {
        final generated = partFile.readAsStringSync();
        final declaration = RegExp(
          r'\b(?:final |sealed |abstract )?class '
          '${RegExp.escape(name)}\\b',
        );
        expect(
          declaration.hasMatch(generated),
          isTrue,
          reason: 'the generated part must emit class $name for \$$name',
        );
      });
    }
  }
}

/// The package root, whether the runner started here or at the workspace
/// root.
Directory _packageRoot() {
  var dir = Directory.current.absolute;
  while (true) {
    final member = Directory('${dir.path}/packages/zuraffa_dashboard');
    if (member.existsSync()) return member;
    if (File('${dir.path}/pubspec.yaml').existsSync() &&
        Directory('${dir.path}/lib').existsSync()) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) {
      fail('no zuraffa_dashboard package above ${Directory.current.path}');
    }
    dir = parent;
  }
}
