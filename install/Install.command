#!/bin/sh
# Double-click on a Mac to install the skill(s) in this folder. No sudo, no network.
# All the work is done by install.sh, which sits next to this file.
cd "$(dirname "$0")" || exit 1
sh ./install.sh "$@"
status=$?
echo
[ "$status" = 0 ] || echo "The install did not finish (see the message above)."
printf 'Press Return to close this window. '
read reply || true
exit "$status"
