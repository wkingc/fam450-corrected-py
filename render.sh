#!/bin/sh
if [ -n "${VIRTUAL_ENV:-}" ]; then
    export RETICULATE_PYTHON="$VIRTUAL_ENV/bin/python"
    export QUARTO_PYTHON="$VIRTUAL_ENV/bin/python"
fi
quarto render fam450-corrected.qmd --no-cache
