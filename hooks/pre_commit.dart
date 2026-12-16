import 'package:hooksman/hooksman.dart';

/// Quotes each path for the shell, so a path with a space stays one argument
/// and no filename can inject shell syntax into the command.
String shellArgs(Iterable<String> paths) =>
    paths.map((p) => "'${p.replaceAll("'", r"'\''")}'").join(' ');

/// Formats and analyzes the files a commit touches, then verifies the
/// federated workspace hygiene (ZFA019) before the commit lands.
Hook main() {
  return PreCommitHook(
    tasks: [
      ShellTask(
        name: 'Format & analyze',
        include: [Glob('**.dart')],
        exclude: [
          Glob('**.g.dart'),
          Glob('**.zorphy.dart'),
          Glob('**.zfa.dart'),
        ],
        commands: (filePaths) => [
          'dart format ${shellArgs(filePaths)}',
          'dart analyze --fatal-infos ${shellArgs(filePaths)}',
        ],
      ),
      ShellTask.always(
        name: 'Workspace verification',
        commands: (_) => ['zfa plugin verify'],
      ),
    ],
  );
}
