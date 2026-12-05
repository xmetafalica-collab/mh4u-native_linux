#!/bin/bash
# MH4U for PC (Linux x64): the program's folder, beside a build of MH4U and zigcc, as a player unpacks it, and with PACK=1
# the release's tar.gz and its SHA-256. Run by scripts/build_pc_linux.sh (or the CI release workflow) after the build:
#   B      the build folder (its bin/ has MH4U and zigcc; the folder goes to B/MH4U, the archive to B)
#   ROOT   this app tree; MH4N its runtime (mh4n); SDL3 SDL 3.4.18 installed (its lib/ may hold libSDL3.so.0)
#   SDL3_SRC (optional) SDL 3.4.18 source, for its LICENSE.txt
#   PY     Python 3.10 or newer; ID the PC code library id (mh4n tools/build_game.py --print-id --pc); PACK=1 the archive
# Nothing of the game goes in: each player builds the game's code library from their own copy.
set -e
: "${B:?}" "${ROOT:?}" "${MH4N:?}" "${SDL3:?}" "${PY:?}" "${ID:?}"
D="$B/MH4U"
rm -rf "$D"
mkdir -p "$D"
cp "$B/bin/MH4U" "$D/"
cp "$B/bin/zigcc" "$D/"
# (SDL3 beside the program: $ORIGIN rpath finds it; skipped when SDL3 was linked statically. -L: a real file, not a dangling link)
if [ -e "$SDL3/lib/libSDL3.so.0" ]; then cp -L "$SDL3/lib/libSDL3.so.0" "$D/libSDL3.so.0"; fi
# (the app's own cheats, faster eating and drinking: the Android app's asset, read beside MH4U)
mkdir -p "$D/cheats" && cp "$ROOT/android/app/src/main/assets/cheats/comer_rapido.txt" "$D/cheats/"
printf '%s\n' "$ID" > "$D/code_library_id.txt"
# the builder's: zigcc and its tools (app_native/pc/pc_builder.cpp unpacks them: mh4n's tools/ and config/), named by the id
"$PY" "$ROOT/scripts/pack_builder_tools.py" --pc "$MH4N" "$D/builder_tools.zip" "$ID" || exit 1
# the licenses (F1, Credits & Licenses, Licenses opens this folder): the Android app's, but its phone builder's and its
# phone GPU drivers' (libadrenotools), with what is the PC's own: the legal notice and the third-party notices, the PC
# builder's tools, SDL3's, and Linux.txt: what each file of the folder is
A="$ROOT/android/app/src/main/assets/licenses"
L="$D/licenses"
rm -rf "$L" && mkdir -p "$L"
for f in "$A"/*.txt; do
  case "$(basename "$f")" in Builder-tools.txt|libadrenotools.txt|MH4U-LEGAL.txt|THIRD_PARTY_NOTICES.txt) ;; *) cp "$f" "$L/" ;; esac
done
{ echo "This notice also covers MH4U for PC (MH4U), the same project's version for Linux and Windows. On PC, the code library each player builds is mh4u_code_native.so on Linux (mh4u_code_native.dll on Windows)."
  echo; echo "Este aviso también cubre MH4U para PC (MH4U), la versión para Linux y Windows del mismo proyecto. En PC, la librería de código que arma cada jugador es mh4u_code_native.so en Linux (mh4u_code_native.dll en Windows)."
  echo; tr -d '\r' < "$A/MH4U-LEGAL.txt"; } > "$L/MH4U-LEGAL.txt"
{ echo "These notices also cover MH4U for PC (MH4U), the same project built for Linux: the parts below are in MH4U, or in libSDL3.so.0 beside it, except what only the Android app has (its Java code and libraries, libadrenotools and the phone builder's launchers). Discord Rich Presence talks to the Discord app with the program's own code, no Discord library. The PC builder's downloads are in Builder-tools.txt."
  echo; tr -d '\r' < "$A/THIRD_PARTY_NOTICES.txt"; } > "$L/THIRD_PARTY_NOTICES.txt"
cp "$ROOT/app_native/pc/licenses/Builder-tools-PC.txt" "$L/Builder-tools.txt"
# SDL3's own license (from its source, else the install's share)
SDL_LIC=""
for c in "$SDL3_SRC/LICENSE.txt" "$SDL3_SRC/COPYING" "$SDL3/share/licenses/SDL3/LICENSE.txt" "$SDL3/LICENSE.txt"; do
  [ -n "$c" ] && [ -f "$c" ] && SDL_LIC="$c" && break
done
if [ -n "$SDL_LIC" ]; then
  { echo "libSDL3.so.0 (when present) is SDL 3.4.18, under its license (below)."; echo; tr -d '\r' < "$SDL_LIC"; } > "$L/SDL3.txt"
else
  echo "SDL3 (zlib-like license): see https://www.libsdl.org/license.php" > "$L/SDL3.txt"
fi
# (what the folder holds and where each license is, in English and Spanish)
{ echo "MH4U for PC (Linux x64): what is in this folder, and where each license is."
  echo; echo "MH4U: the program, under the project's license (MH4U-GPL-3.0.txt) with its additional terms (MH4U-ADDITIONAL-TERMS.txt). THIRD_PARTY_NOTICES.txt lists the third-party code in it, each with its license file here, and SDL3 (SDL3.txt)."
  echo; echo "zigcc, builder_tools.zip and code_library_id.txt: the project's own files, under its license (builder_tools.zip: the tools that make the game code). cheats: the project's own optional cheats, off."
  echo; echo "Nothing of the game is included: each player makes the game code library, mh4u_code_native.so, from their own copy of the game. The Vulkan loader and the OpenGL driver are the graphics card's."
  echo; echo "Monster Hunter is a trademark of the Great C. This project is not affiliated with, endorsed by or sponsored by the Great C or the Great N (MH4U-LEGAL.txt)."
  echo; echo "----------------------------------------"
  echo; echo "MH4U para PC (Linux x64): qué hay en esta carpeta y dónde está cada licencia."
  echo; echo "MH4U: el programa, con la licencia del proyecto (MH4U-GPL-3.0.txt) y sus términos adicionales (MH4U-ADDITIONAL-TERMS.txt). THIRD_PARTY_NOTICES.txt lista el código de terceros que lleva dentro, cada uno con su archivo de licencia aquí, y SDL3 (SDL3.txt)."
  echo; echo "zigcc, builder_tools.zip y code_library_id.txt: archivos propios del proyecto, con su licencia (builder_tools.zip: las herramientas que crean el código del juego). cheats: los trucos opcionales del proyecto, apagados."
  echo; echo "No incluye nada del juego: cada jugador arma la librería de código del juego, mh4u_code_native.so, con su propia copia del juego. El cargador de Vulkan y el controlador de OpenGL son los de la tarjeta gráfica."
  echo; echo "Monster Hunter es una marca de la Gran C. Este proyecto no está afiliado, respaldado ni patrocinado por la Gran C ni la Gran N (MH4U-LEGAL.txt)."
} > "$L/Linux.txt"
# (every license file Linux.txt names is there)
for f in MH4U-GPL-3.0 MH4U-ADDITIONAL-TERMS THIRD_PARTY_NOTICES SDL3 DearImGui glslang plume volk VulkanMemoryAllocator \
         Vulkan-Headers fmt xxHash CityHash inih LodePNG bc7enc FSR1 BasisUniversal Zstandard ENet libsecp256k1 HIDAPI Fonts SystemArchives MHGURecomp-MIT \
         Builder-tools MH4U-LEGAL; do
  [ -f "$L/$f.txt" ] || { echo "licenses: $f.txt is missing"; exit 1; }
done
# (the short guide at the folder's top: app_native/pc/README_linux.txt, English and Spanish)
cp "$ROOT/app_native/pc/README_linux.txt" "$D/README.txt"
ls -la "$D"
# PACK=1: the release's archive, MH4U-Linux-<version>.tar.gz (app_version.h's MH4U_APP_VERSION), and its SHA-256 beside it
if [ "${PACK:-0}" = 1 ]; then
  VERSION=$(sed -n 's/^#define MH4U_APP_VERSION "\(.*\)"/\1/p' "$ROOT/app_native/app_version.h" | tr -d '\r')
  [ -n "$VERSION" ] || { echo "pack: no MH4U_APP_VERSION in app_version.h"; exit 1; }
  Z="MH4U-Linux-$VERSION.tar.gz"
  rm -f "$B/$Z" "$B/$Z.sha256"
  (cd "$B" && tar -czf "$Z" MH4U)
  (cd "$B" && sha256sum "$Z" > "$Z.sha256")
  echo "pack: $B/$Z ($(du -k "$B/$Z" | cut -f1) KB)"; echo "SHA-256: $(cut -d' ' -f1 "$B/$Z.sha256")"
fi
echo "BUILD_PC_LINUX_DONE $(date +%T)"