#!/bin/zsh
# Construit mHAZE.app, signée puis installée dans le dossier des applis personnelles. Remplace les fichiers, ne supprime rien.
#   DEV=1        : édition « mHAZE DEV.app » (bundle id …dev, données à part) dans dev/work/build, non installée.
#   NO_INSTALL=1 : ne pas installer.   UNIVERSAL=1 : arm64 + x86_64 (publication).   VERSION=x.y.z : version.
set -euo pipefail
cd "$(dirname "$0")"
TOOLS="/Volumes/OWC 6To/TAF/DEV/_TOOLS"; SOCLE=/Volumes/SKYRIM/TOOLS/DESIGN/Socle/swift
VERSION="${VERSION:-$( (git tag --list 'v[0-9]*' --sort=-v:refname 2>/dev/null || true) | head -1 | sed 's/^v//')}"
VERSION="${VERSION:-1.0.0}"
BUILD="$(git rev-list --count HEAD 2>/dev/null || echo 1)"
if [ -n "${DEV:-}" ]; then NAME="mHAZE DEV"; ID="fr.stephan.mhaze.dev"; OPT=(-Onone -g); else NAME="mHAZE"; ID="fr.stephan.mhaze"; OPT=(-O -whole-module-optimization); fi
DEST="${INSTALL_DIR:-$HOME/Applications/Applications Personnelles}"
OUT=dev/work/build; APP="$OUT/$NAME.app"

# fichiers communs, recopiés à chaque build
for f in Socle InterfaceZoom TitleBand; do [ -f "$SOCLE/$f.swift" ] && cp "$SOCLE/$f.swift" Sources/; done
for f in Updater UpdaterView; do [ -f "$TOOLS/shared/$f.swift" ] && cp "$TOOLS/shared/$f.swift" Sources/; done
sed -i '' -e "s/St.phan/l'auteur/g" Sources/{Socle,TitleBand,InterfaceZoom,Updater,UpdaterView}.swift
[ -f assets/mHAZE.icns ] && [ -f assets/compile/Assets.car ] || ./assets/make_icon.sh

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$OUT/obj"
ARCHS=(arm64); [ -n "${UNIVERSAL:-}" ] && ARCHS=(arm64 x86_64)
BINS=()
for arch in $ARCHS; do swiftc $OPT -swift-version 5 -target $arch-apple-macos14.0 -o "$OUT/obj/$arch" Sources/*.swift; BINS+=("$OUT/obj/$arch"); done
lipo -create $BINS -output "$APP/Contents/MacOS/mHAZE"
[ -n "${DEV:-}" ] || strip -x "$APP/Contents/MacOS/mHAZE"
sed -e "s/__ID__/$ID/g" -e "s/__NAME__/$NAME/g" -e "s/__VERSION__/$VERSION/g" -e "s/__BUILD__/$BUILD/g" Resources/Info.plist > "$APP/Contents/Info.plist"
cp assets/mHAZE.icns "$APP/Contents/Resources/AppIcon.icns"
cp assets/compile/Assets.car "$APP/Contents/Resources/"
cp -R Resources/fonts Resources/*.lproj "$APP/Contents/Resources/"
SIGN_RUNTIME=1 "$TOOLS/sign_app.sh" "$APP"
echo "OK : $APP"

if [ -z "${DEV:-}" ] && [ -z "${NO_INSTALL:-}" ]; then
  "$APP/Contents/MacOS/mHAZE" --selftest > "$OUT/selftest.txt" || { cat "$OUT/selftest.txt"; exit 1; }
  mkdir -p "$DEST"
  osascript -e "if application id \"$ID\" is running then tell application id \"$ID\" to quit" 2>/dev/null || true
  ditto "$APP" "$DEST/$NAME.app"
  echo "Installée : $DEST/$NAME.app"
fi
