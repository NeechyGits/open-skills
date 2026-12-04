#!/bin/sh
# Builds the shareable zips into dist-zips/.
# The work is done by build-zips.py (Python 3, standard library only).
exec python3 "$(dirname "$0")/build-zips.py" "$@"
