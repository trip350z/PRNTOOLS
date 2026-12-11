#!/bin/sh
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")" && pwd)
LAZBUILD=${LAZBUILD:-lazbuild}
FPC=${FPC:-fpc}
LAZBUILD=$(command -v "$LAZBUILD") || { echo "Missing lazbuild: install Lazarus first." >&2; exit 1; }
FPC=$(command -v "$FPC") || { echo "Missing fpc: install Free Pascal first." >&2; exit 1; }
CPU=$("$FPC" -iTP)
OS=$("$FPC" -iTO)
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
CONFIG=${PRNTOOL_CONFIG:-"$ROOT/.lazarus-config-$CPU-$OS-$WS"}
if [ "$OS" = linux ] && [ "$WS" = gtk2 ]; then
  if ! pkg-config --exists gtk+-2.0; then
    echo "GTK2 development files missing. On Ubuntu/Debian: sudo apt install libgtk2.0-dev" >&2
    exit 1
  fi
fi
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
cp "$ROOT/FOM_HEADER.txt" "$OUTPUT/FOM_HEADER.txt"
echo "Built editor: $OUTPUT/FomDesignerLCL$SUFFIX"
echo "GUI checks (desktop required): FomDesignerLCL --selftest /absolute/path/to/examples/quickstart.fom"
