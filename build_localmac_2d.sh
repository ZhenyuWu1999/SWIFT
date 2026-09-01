#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
build_dir="${BUILD_DIR:-${repo_root}/build-localmac}"
jobs="${JOBS:-8}"

cd "${repo_root}"
if [[ ! -x configure ]]; then
  ./autogen.sh
fi

mkdir -p "${build_dir}"
cd "${build_dir}"

"${repo_root}/configure" \
  CC=clang \
  MPICC=mpicc \
  --enable-mpi \
  --disable-compiler-warnings \
  --disable-vec \
  --with-hdf5=/opt/homebrew/bin/h5pcc \
  --with-hydro=sphenix \
  --with-hydro-dimension=2 \
  --without-fftw \
  --without-gsl \
  --without-metis \
  --without-parmetis \
  --without-jemalloc \
  --without-tbbmalloc \
  --without-numa

make -j "${jobs}"

echo "Serial executable: ${build_dir}/swift"
echo "MPI executable:    ${build_dir}/swift_mpi"
