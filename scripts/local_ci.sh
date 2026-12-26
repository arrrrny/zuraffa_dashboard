#!/usr/bin/env sh
# The local gate: zci reproduces this repository's pull_request workflows.
# Run it as `sh scripts/local_ci.sh` (or `./scripts/local_ci.sh` once
# scripts/install_hooks.sh has made it executable).
set -eu

# The zuraffa_ci engine pin (issue #12): the guard activates the engine when
# the globally activated one does not satisfy it; exit 2 on failure.
ZURAFFA_CI_VERSION="${ZURAFFA_CI_VERSION:-^1.5.7}"
export ZURAFFA_CI_VERSION

. "$(dirname "$0")/zci_engine.sh"
zci_engine_guard || exit 2

exec dart run zuraffa_ci:local_ci "$@"
