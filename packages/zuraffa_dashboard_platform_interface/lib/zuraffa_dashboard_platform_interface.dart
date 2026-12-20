/// zuraffa_dashboard_platform_interface — the native contract for the
/// zuraffa_dashboard federated plugin family.
///
/// Exposes [ZuraffaDashboardPlatform], the contract platform packages
/// (android/ios/macos) implement over the `zuraffa_dashboard`
/// MethodChannel, [MethodChannelZuraffaDashboard], the shared channel
/// protocol driven by an OS package's transport, [DefaultZuraffaDashboardPlatform],
/// the safe fallback used before any platform package registers, and
/// [zuraffaDashboardPlatforms], the resettable registry (zuraffa_core#362)
/// that owns the current implementation.
library;

export 'src/dashboard_platform_interface.dart';
