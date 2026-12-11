#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")" && pwd)
LAZBUILD=${LAZBUILD:-lazbuild}
FPC=${FPC:-fpc}
LAZBUILD=$(command -v "$LAZBUILD")
FPC=$(command -v "$FPC")
CONFIG=${PRNTOOL_CONFIG:-"$ROOT/.lazarus-config"}
LAZARUS_DIR=${LAZARUS_DIR:-}
if [ -z "$LAZARUS_DIR" ] && [ -d "$(dirname "$LAZBUILD")/lcl" ]; then
  LAZARUS_DIR=$(dirname "$LAZBUILD")
fi
case "$(uname -s)" in
  Darwin) DEFAULT_WS=cocoa ;;
  MINGW*|MSYS*|CYGWIN*) DEFAULT_WS=win32 ;;
  *) DEFAULT_WS=gtk2 ;;
esac
WS=${LCL_WIDGETSET:-$DEFAULT_WS}
build() {
  if [ -n "$LAZARUS_DIR" ]; then
    "$LAZBUILD" --pcp="$CONFIG" --lazarusdir="$LAZARUS_DIR" --ws="$WS" --compiler="$FPC" "$@"
  else
    "$LAZBUILD" --pcp="$CONFIG" --ws="$WS" --compiler="$FPC" "$@"
  fi
}
build --add-package-link "$ROOT/../source-lcl/prntoolruntime.lpk"
build "$ROOT/FomDesignerLCL.lpi"
build "$ROOT/ModelChecks.lpi"
CPU=$("$FPC" -iTP)
OS=$("$FPC" -iTO)
OUTPUT="$ROOT/build/$CPU-$OS/$WS"
SUFFIX=
case "$OS" in win32|win64) SUFFIX=.exe ;; esac
"$OUTPUT/ModelChecks$SUFFIX"
echo "Built editor: $OUTPUT/FomDesignerLCL$SUFFIX"
echo "GUI checks (desktop required): FomDesignerLCL --selftest /absolute/path/to/examples/quickstart.fom"
