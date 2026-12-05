#!/bin/bash
# Builds MH4U for PC (Linux x64): MH4U, the same app as the Windows build, with the system clang/gcc, the
# system SDL3 (or one built by scripts/build_sdl3.sh), CMake + Ninja and Python 3.10+.
#
#   bash scripts/build_pc_linux.sh            (Release)
#   TYPE=RelWithDebInfo bash scripts/build_pc_linux.sh
#
# Needs CMake 3.25+, Ninja, a C/C++ compiler (clang or gcc), Python 3.10+, and SDL3 3.4.18 (pkg-config, or
# SDL3_DIR). TYPE=RelWithDebInfo keeps the symbols; the default is a Release at -O2. Extra CMake arguments are
# forwarded (e.g. -DSDL3_DIR=/path/to/sdl3).
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CMAKE=${CMAKE:-cmake}; NINJA=${NINJA:-ninja}; PYTHON=${PYTHON:-python3}
ID=$("$PYTHON" "$ROOT/mh4n/tools/build_game.py" --print-id --pc)
B="$ROOT/build/pc"
TYPE=${TYPE:-Release}
"$CMAKE" -S "$ROOT/app_native" -B "$B" -G Ninja -DCMAKE_MAKE_PROGRAM="$NINJA" \
  -DCMAKE_BUILD_TYPE=$TYPE -DMH4N_DIR="$ROOT/mh4n" -DMH4U_PC_CODE_ID=$ID "$@"
"$CMAKE" --build "$B" --target MH4U zigcc --parallel