#!/bin/bash


#  Locate the Apptainer/Singularity image
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SIF_PATH="$SCRIPT_DIR/../../CONTAINERS/Images/svim-asm.sif"


# Check if container exists
if [ ! -f "$SIF_PATH" ]; then
	echo "Error: Singularity image not found at: $SIF_PATH"
	exit 1
fi

# Optional bind directories (comma-separated)
# Example: export BIND_DIRS="/ifs,/home/user/data,/scratch"
BIND_ARGS=()

if [ -n "${BIND_DIRS:-}" ]; then
    BIND_ARGS=(--bind "$BIND_DIRS")
fi

# Run svim-asm from the container
singularity run "${BIND_ARGS[@]}" "$SIF_PATH" "$@"
