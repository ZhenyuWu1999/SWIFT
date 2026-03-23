#!/bin/bash

# ./getGlass.sh
# Assumes the required glass file is already present locally.
# if [ ! -e greshoVortex_128.hdf5 ]
# then
#     echo "Generating initial conditions for the Gresho-Chan vortex example..."
#     python3 makeIC.py
# fi

# Run SWIFT
../../../swift --hydro --threads=1 gresho128_sphinx.yml 2>&1 | tee output.log

# Plot the solution
# python3 plotSolution.py 11
