#!/usr/bin/env bash

# Copies the strings of the site and their translations from a checkout of lishogi, for the modules
# that are in translation/source already.
#
# Usage: scripts/update-site-translations.sh path/to/lishogi

set -euo pipefail

lishogi="${1:?Usage: $0 path/to/lishogi}/translation"
translation="$(dirname "$0")/../translation"

for source in "$translation"/source/*.xml; do
  module="$(basename "$source" .xml)"
  if [ "$module" = mobile ]; then continue; fi
  cp "$lishogi/source/$module.xml" "$source"
  rm -rf "${translation:?}/dest/$module"
  cp -r "$lishogi/dest/$module" "$translation/dest/$module"
done
