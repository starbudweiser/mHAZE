#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")"
swift make_icon.swift mHAZE_1024.png
S=$(mktemp -d)/mHAZE.iconset; mkdir -p "$S"
for n in 16 32 128 256 512; do
  sips -z $n $n mHAZE_1024.png --out "$S/icon_${n}x${n}.png" >/dev/null
  sips -z $((n*2)) $((n*2)) mHAZE_1024.png --out "$S/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns "$S" -o mHAZE.icns
# Format Apple : garde le fond jaune quand macOS affiche les icônes en sombre (sinon il le remplace par du noir).
# Le fond est un calque de l'image, et non le remplissage de l'icône, que macOS remplace.
xcrun actool "$PWD/AppIcon.icon" --compile "$PWD/compile" --platform macosx --minimum-deployment-target 14.0 --app-icon AppIcon \
  --output-partial-info-plist "$(mktemp)" >/dev/null
