#!/bin/bash
#SBATCH --job-name=SwiftHydro
#SBATCH --time=00:10:00
#SBATCH --ntasks=4
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --output=SwiftHydro-%j.log

set -euo pipefail

ROOT_DIR="/home/zwu/SWIFT"
BUILD_ROOT="${ROOT_DIR}/builds"

# Hard-code the SWIFT build and parameter file for this run here.
SOLVER="sphenix"
DIMENSION="2d"
PAR_FILE="${ROOT_DIR}/examples/HydroTests/GreshoVortex_2D/gresho128.yml"
OUTPUT_DIR="/home/zwu/Hydro_data_analysis/Data_Swift/gresho_2d/equivalentNngb400/n128_sphenix"

BINARY="${BUILD_ROOT}/${SOLVER}-${DIMENSION}/swift"

if [ ! -x "${BINARY}" ]; then
  echo "SWIFT binary not found: ${BINARY}"
  echo "Build it first with:"
  echo "  SWIFT_BUILD_ROOT=${BUILD_ROOT} ${ROOT_DIR}/swift_build_solver.sh ${SOLVER} ${DIMENSION}"
  exit 1
fi

if [ ! -f "${PAR_FILE}" ]; then
  echo "Parameter file not found: ${PAR_FILE}"
  exit 1
fi

IC_FILE="$(awk -F: '/^[[:space:]]*file_name[[:space:]]*:/{value=substr($0, index($0, ":") + 1); sub(/[[:space:]]*#.*/, "", value); gsub(/^[[:space:]]+|[[:space:]]+$/, "", value); print value; exit}' "${PAR_FILE}")"

if [ ! -f "${IC_FILE}" ]; then
  echo "Initial conditions not found: ${IC_FILE}"
  echo "Please generate the ICs before submitting this job."
  exit 1
fi

mkdir -p "${OUTPUT_DIR}"

SLURM_LOG="${OUTPUT_DIR}/SwiftHydro-${SLURM_JOBID:-no_slurm_jobid}.$(date +"%Y%m%d_%H%M%S").log"
SWIFT_LOG="${OUTPUT_DIR}/Log-SWIFT.${SLURM_JOBID:-no_slurm_jobid}.$(date +"%Y%m%d_%H%M%S")"

exec > "${SLURM_LOG}" 2>&1

echo "Running on $(hostname)"
echo "Job ID: ${SLURM_JOBID:-no_slurm_jobid}"
echo "Solver: ${SOLVER}"
echo "Dimension: ${DIMENSION}"
echo "Binary: ${BINARY}"
echo "Parameter file: ${PAR_FILE}"
echo "Initial conditions: ${IC_FILE}"
echo "Output directory: ${OUTPUT_DIR}"
echo "Threads: ${SLURM_CPUS_PER_TASK:-8}"
echo "Slurm/runtime log: ${SLURM_LOG}"
echo "SWIFT stdout log: ${SWIFT_LOG}"

cd "${OUTPUT_DIR}"
srun "${BINARY}" --hydro --threads="${SLURM_CPUS_PER_TASK:-8}" "${PAR_FILE}" > "${SWIFT_LOG}" 2>&1
