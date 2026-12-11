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
build --add-package-link "$ROOT/prntoolruntime.lpk"
build --add-package-link "$ROOT/prntooldesign.lpk"
build -B "$ROOT/prntoolruntime.lpk"
build -B "$ROOT/prntooldesign.lpk"
build -B "$ROOT/tests/core_checks.lpi"
build -B "$ROOT/tests/render_checks.lpi"
build -B "$ROOT/examples/prntool_demo.lpi"
CPU=$("$FPC" -iTP)
OS=$("$FPC" -iTO)
OUTPUT="$ROOT/build/$CPU-$OS/$WS"
SUFFIX=
case "$OS" in win32|win64) SUFFIX=.exe ;; esac
"$OUTPUT/core_checks$SUFFIX"
"$OUTPUT/render_checks$SUFFIX" "$OUTPUT" "$ROOT/examples/sample.fom"
echo "Build and checks passed: $CPU-$OS / $WS"
