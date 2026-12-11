#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")" && pwd)
FPC=${FPC:-fpc}
OUTPUT="$ROOT/build/$("$FPC" -iTP)-$("$FPC" -iTO)/${LCL_WIDGETSET:-gtk2}"
"$OUTPUT/ModelChecks"
if command -v xvfb-run >/dev/null 2>&1; then
  xvfb-run -a "$OUTPUT/FomDesignerLCL" --selftest "$ROOT/examples/quickstart.fom"
else
  "$OUTPUT/FomDesignerLCL" --selftest "$ROOT/examples/quickstart.fom"
fi
cat "$OUTPUT/editor-selftest.log"
