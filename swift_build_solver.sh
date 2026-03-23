#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="${SCRIPT_DIR}"
BUILD_ROOT="${SWIFT_BUILD_ROOT:-/home/zwu/SWIFT/builds}"
MAKE_JOBS="${SWIFT_BUILD_JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1)}"

usage() {
    cat <<'EOF'
Usage:
  ./swift_build_solver.sh <solver> [2d|3d]
  ./swift_build_solver.sh --list

Create or update a dedicated out-of-source SWIFT build for one hydro solver.

Arguments:
  <solver>     Hydro scheme to compile, e.g. sphenix, gadget2, pressure-energy
  [2d|3d]      Optional hydro dimensionality. Defaults to 2d.

Environment:
  SWIFT_BUILD_ROOT   Root directory for out-of-source builds.
                     Default: /home/zwu/swift-builds
  SWIFT_BUILD_JOBS   Parallel make jobs.
                     Default: detected CPU count

Examples:
  ./swift_build_solver.sh sphenix
  ./swift_build_solver.sh gadget2 2d
  ./swift_build_solver.sh pressure-energy 3d
EOF
}

list_solvers() {
    cat <<'EOF'
Supported SWIFT hydro schemes:
  gadget2
  minimal
  pressure-entropy
  pressure-energy
  pressure-energy-monaghan
  phantom
  gizmo-mfv
  gizmo-mfm
  shadowswift
  planetary
  remix
  sphenix
  gasoline
  anarchy-pu
EOF
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 1
fi

case "$1" in
    -h|--help)
        usage
        exit 0
        ;;
    --list)
        list_solvers
        exit 0
        ;;
esac

SOLVER="$1"
DIMENSION_LABEL="${2:-2d}"

case "$DIMENSION_LABEL" in
    2d|2D)
        DIMENSION=2
        DIMENSION_LABEL="2d"
        ;;
    3d|3D)
        DIMENSION=3
        DIMENSION_LABEL="3d"
        ;;
    *)
        echo "Unknown dimensionality: ${DIMENSION_LABEL}" >&2
        echo "Use 2d or 3d." >&2
        exit 2
        ;;
esac

case "$SOLVER" in
    gadget2|minimal|pressure-entropy|pressure-energy|pressure-energy-monaghan|phantom|gizmo-mfv|gizmo-mfm|shadowswift|planetary|remix|sphenix|gasoline|anarchy-pu)
        ;;
    *)
        echo "Unknown solver: ${SOLVER}" >&2
        echo >&2
        list_solvers >&2
        exit 3
        ;;
esac

if [[ ! -f "${SOURCE_DIR}/configure" ]]; then
    echo "Could not find configure in source tree: ${SOURCE_DIR}" >&2
    exit 4
fi

BUILD_DIR="${BUILD_ROOT}/${SOLVER}-${DIMENSION_LABEL}"
CONFIGURE_CMD=(
    "${SOURCE_DIR}/configure"
    --disable-doxygen-doc
    --with-hydro="${SOLVER}"
    --with-hydro-dimension="${DIMENSION}"
)

mkdir -p "${BUILD_DIR}"

echo "Source dir   : ${SOURCE_DIR}"
echo "Build root   : ${BUILD_ROOT}"
echo "Build dir    : ${BUILD_DIR}"
echo "Solver       : ${SOLVER}"
echo "Dimension    : ${DIMENSION_LABEL}"
echo "Make jobs    : ${MAKE_JOBS}"
echo

cd "${BUILD_DIR}"

printf '+'
for arg in "${CONFIGURE_CMD[@]}"; do
    printf ' %q' "$arg"
done
printf '\n'
"${CONFIGURE_CMD[@]}"
echo

echo "+ make -j ${MAKE_JOBS}"
make -j "${MAKE_JOBS}"
echo

echo "Build completed."
echo "Binary: ${BUILD_DIR}/swift"
"${BUILD_DIR}/swift" --version
