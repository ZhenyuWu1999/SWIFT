#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="${SCRIPT_DIR}"
BUILD_ROOT="${SWIFT_BUILD_ROOT:-/home/zwu/swift-builds}"

usage() {
    cat <<'EOF'
Usage:
  ./swift_run_solver_case.sh <solver> <2d|3d> <param-file> [swift-options...]

Run a SWIFT parameter file with the dedicated out-of-source build for the
chosen hydro solver and dimension.

Arguments:
  <solver>           Hydro scheme name, e.g. sphenix, gadget2, pressure-energy
  <2d|3d>            Hydro dimensionality used for that build
  <param-file>       Path to the SWIFT YAML parameter file
  [swift-options...] Extra arguments forwarded to the SWIFT binary before the
                     parameter file. Example: --hydro --threads=8

Environment:
  SWIFT_BUILD_ROOT   Root directory for out-of-source builds.
                     Default: /home/zwu/swift-builds

Examples:
  ./swift_run_solver_case.sh sphenix 2d examples/HydroTests/GreshoVortex_2D/gresho48_sphinx.yml --hydro --threads=8
  ./swift_run_solver_case.sh gadget2 2d examples/HydroTests/GreshoVortex_2D/gresho48_gadget2.yml --hydro
EOF
}

if [[ $# -lt 3 ]]; then
    usage
    exit 1
fi

SOLVER="$1"
DIMENSION_LABEL="$2"
PARAM_FILE="$3"
shift 3

case "$DIMENSION_LABEL" in
    2d|2D)
        DIMENSION_LABEL="2d"
        ;;
    3d|3D)
        DIMENSION_LABEL="3d"
        ;;
    *)
        echo "Unknown dimensionality: ${DIMENSION_LABEL}" >&2
        echo "Use 2d or 3d." >&2
        exit 2
        ;;
esac

if [[ "${PARAM_FILE}" != /* ]]; then
    PARAM_FILE="${SOURCE_DIR}/${PARAM_FILE}"
fi

if [[ ! -f "${PARAM_FILE}" ]]; then
    echo "Parameter file not found: ${PARAM_FILE}" >&2
    exit 3
fi

BUILD_DIR="${BUILD_ROOT}/${SOLVER}-${DIMENSION_LABEL}"
BINARY="${BUILD_DIR}/swift"

if [[ ! -x "${BINARY}" ]]; then
    echo "SWIFT binary not found: ${BINARY}" >&2
    echo "Build it first with:" >&2
    echo "  ${SOURCE_DIR}/swift_build_solver.sh ${SOLVER} ${DIMENSION_LABEL}" >&2
    exit 4
fi

RUN_ARGS=("$@")
if [[ ${#RUN_ARGS[@]} -eq 0 ]]; then
    RUN_ARGS=(--hydro)
fi

echo "Binary       : ${BINARY}"
echo "Parameter    : ${PARAM_FILE}"
echo "Solver       : ${SOLVER}"
echo "Dimension    : ${DIMENSION_LABEL}"
printf 'Command      : %q' "${BINARY}"
for arg in "${RUN_ARGS[@]}"; do
    printf ' %q' "${arg}"
done
printf ' %q\n' "${PARAM_FILE}"
echo

exec "${BINARY}" "${RUN_ARGS[@]}" "${PARAM_FILE}"
