import 'package:hooksman/hooksman.dart';

/// Runs the full workspace suite before a push: the branch on the remote is
/// the only copy of the work, so nothing leaves the machine unverified.
Hook main() {
  return PrePushHook(
    tasks: [
      ShellTask.always(
        name: 'Full workspace suite',
        commands: (_) => [
          'flutter test --concurrency=2 packages/zuraffa_dashboard/test '
              'packages/zuraffa_dashboard_platform_interface/test',
        ],
      ),
    ],
  );
}
