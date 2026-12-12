import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// Unwraps a [Result], rethrowing its typed failure.
///
/// Use-case bodies call kernel services that already answer a [Result]; this
/// keeps them on the `execute` contract (a plain value or a typed
/// [AppFailure] the kernel template converts to `Err`).
extension DashboardResultUnwrap<T> on Result<T, AppFailure> {
  /// The success value, or the carried failure thrown.
  T get orThrow => switch (this) {
    Ok<T, AppFailure>(:final value) => value,
    Err<T, AppFailure>(:final failure) => throw failure,
  };
}

/// Unwraps a Zorphy boundary decode into a typed [AppFailure].
extension ZorphyBoundaryUnwrap<T> on ZorphyBoundaryResult<T> {
  /// The decoded value, or a [AppFailure.boundaryViolation] carrying every
  /// field violation the decoder found.
  T get orThrow => switch (this) {
    BoundaryOk<T>(:final value) => value,
    BoundaryErr<T>(:final targetType, :final violations) =>
      throw AppFailure.boundaryViolation(
        message: 'Boundary decode failed for target type $targetType',
        violations: violations,
        code: 'boundary.invalid_payload',
      ),
  };
}
