#!/bin/bash

# Path to the Apptainer/Singularity image
SIF_PATH="../USERtools/svim-asm.sif"
# Bind working/data directories to be used with singularity container
BIND_DIRS="/ifs"

# Check if container exists
if [ ! -f "$SIF_PATH" ]; then
	echo "Error: Singularity image not found at: $SIF_PATH"
	exit 1
fi

# Run svim-asm from the container, passing all command-line arguments
singularity run --bind "$BIND_DIRS" "$SIF_PATH" "$@"
