#!/bin/bash
# Illustrations des PDF (FLUX local, modèle Socle). Une image déjà présente n'est pas refaite.
cd "$(dirname "$0")/../.."
I=dev/docs/img; X=/Volumes/SKYRIM/TOOLS/DESIGN/Socle/pdf/illustrations.sh
dessine() { [ -f "$I/$1.jpg" ] || "$X" "$I" "pale sky blue" "$1" "$2" "${3:-43}"; }
dessine cover-conception "a single glowing round lamp disc inside a large black ring, floating above black rolling hills"
dessine cover-bouton "one large round dial knob on a plain wall, a single short marker line, no person, no hand" 47
dessine cover-documentation "an open book lit by one small round lamp, the rest in shadow"
dessine ch-idee "one lit window in a dark tall building at night"
dessine ch-pile "three empty flat rectangles overlapping like stacked cards, the front one pale blue, the others black, no person, no figure" 47
dessine ch-fenetre "a simple window frame with one bright pane and three dark panes"
dessine ch-icone "a small round pebble resting inside a large ring"
dessine ch-debut "an open door with light coming through, seen from a dark room"
dessine ch-usage "a person reading at a desk under a single hanging lamp, dark room"
