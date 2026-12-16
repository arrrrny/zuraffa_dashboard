import 'package:hooksman/hooksman.dart';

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
          'dart format ${filePaths.join(' ')}',
          'dart analyze --fatal-infos ${filePaths.join(' ')}',
        ],
      ),
      ShellTask.always(
        name: 'Workspace verification',
        commands: (_) => ['zfa plugin verify'],
      ),
    ],
  );
}
