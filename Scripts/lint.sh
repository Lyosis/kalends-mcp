#!/bin/bash
#
# Lints the package with the repository's .swiftlint.yml and fails on any
# violation, warnings included. Run it before every commit.
#
#   Scripts/lint.sh
#
# Measured with SwiftLint 0.65.1 (brew install swiftlint).

set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v swiftlint >/dev/null 2>&1; then
	echo "swiftlint is not installed: brew install swiftlint" >&2
	exit 1
fi

# --strict turns every warning into a failure; --no-cache so a stale cache can
# never report a clean tree that is not.
swiftlint lint --strict --no-cache --quiet
