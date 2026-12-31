"""mHAZE, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover-conception.jpg")
d.cover(("Une appli de barre des menus qui assombrit tout ce qui se trouve derrière la fenêtre où vous travaillez, sur Mac.",
         "A menu bar app for Mac that dims everything behind the window you are working in."))
d.toc()

S = ("Pourquoi mHAZE", "Why mHAZE")
d.opener(1, S, ("Sur un grand écran, les fenêtres ouvertes attirent l'œil autant que celle où vous écrivez. mHAZE les met dans l'ombre et laisse la vôtre nette.",
                "On a large display, open windows draw the eye as much as the one you are typing in. mHAZE puts them in shadow and leaves yours clear."),
         "ch-idee.jpg", ("Présentation", "Overview"))
d.add(title(S, ("Ce que fait l'appli", "What the app does")) +
      cards([("Un voile réglable", "Intensité de 0 à 100 %, flou de l'arrière-plan facultatif, fondu jusqu'à 5 secondes et cinq couleurs.",
              "An adjustable veil", "Intensity from 0 to 100%, optional background blur, a fade of up to 5 seconds and five colors."),
             ("Il suit votre travail", "Vous changez de fenêtre, le voile se déplace. La fenêtre active seule, ou toutes les fenêtres de son appli placées devant.",
              "It follows your work", "Switch windows and the veil moves. Keep only the active window clear, or all the windows of its app that sit in front."),
             ("Il s'efface seul", "Rien sur le bureau, en plein écran, dans Mission Control, ni avec les applis de votre liste de pause.",
              "It steps aside", "Nothing on the desktop, in full screen, in Mission Control or with the apps on your pause list."),
             ("Plusieurs écrans", "Une fenêtre nette par écran, ou tous les écrans voilés sauf celui où vous travaillez.",
              "Several displays", "One clear window per display, or every display dimmed except the one you are working on.")]), S)
d.add(title(S, ("Une seule fenêtre de réglage", "One settings window")) +
      shot("main", ("Le voile à gauche, les fenêtres à garder nettes et la liste de pause à droite.",
                    "The veil on the left, the windows to keep clear and the pause list on the right.")), S)

S = ("Comment ça marche", "How it works")
d.opener(2, S, ("Ouvrez l'appli, réglez l'intensité une fois, puis oubliez-la.", "Open the app, set the intensity once, then forget about it."),
         "ch-usage.jpg", ("Fonctionnement", "How it works"), right=True)
d.add(title(S, ("En quatre gestes", "In four moves")) +
      steps([("<b>Ouvrir.</b> Le voile se pose derrière la fenêtre active et une bulle montre l'icône.",
              "<b>Open.</b> The veil settles behind the active window and a bubble points to the icon."),
             ("<b>Faire défiler sur l'icône.</b> L'intensité change aussitôt.",
              "<b>Scroll over the icon.</b> The intensity changes right away."),
             ("<b>Cliquer.</b> Un panneau propose la pause, l'intensité, les réglages et Quitter. Le clic droit ouvre le menu.",
              "<b>Click.</b> A panel offers pause, intensity, settings and Quit. A right-click opens the menu."),
             ("<b>Couper quand il faut.</b> ⌃⌥⌘H met le voile en pause et le rétablit ; vous pouvez choisir un autre raccourci.",
              "<b>Turn it off when needed.</b> ⌃⌥⌘H pauses the veil and brings it back; you can choose another shortcut.")]) +
      note(("Aucune autorisation n'est nécessaire. Le contrôle du Mac, facultatif, rend immédiat le suivi entre les fenêtres d'une même appli.",
            "No permission is required. Control of the Mac is optional and makes mHAZE follow windows of the same app at once.")), S)

S = ("En bref", "At a glance")
d.opener(3, S, ("Fiche technique et limites connues.", "Technical facts and known limits."), "ch-pile.jpg", ("En bref", "At a glance"))
d.add(title(S, ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Système", "macOS 14 ou plus · Apple Silicon et Intel"], ["System", "macOS 14 or later · Apple Silicon and Intel"]),
             (["Langues", "Français, anglais, espagnol, italien"], ["Languages", "French, English, Spanish, Italian"]),
             (["Apparence", "Thèmes sombre et sable, police très lisible, texte jusqu'à 150 %, interface de 90 à 150 %"], ["Appearance", "Dark and sand themes, highly legible font, text up to 150%, interface from 90 to 150%"]),
             (["Confidentialité", "Lit la place et l'ordre des fenêtres, jamais leur titre ni leur contenu. Internet sert à la recherche de mises à jour."], ["Privacy", "Reads window position and order, never titles or contents. The Internet is used to check for updates."])]) +
      h3(("À savoir", "Good to know")) +
      bullets([("Le flou repose sur une interface privée de macOS. Si une mise à jour du système la retire, le réglage disparaît et le reste continue de fonctionner.",
                "The blur relies on a private macOS interface. If a system update removes it, the setting disappears and everything else keeps working."),
               ("Une fenêtre passée derrière une autre appli reste voilée, même avec « Toute l'appli ».",
                "A window behind another app stays dimmed, even with Whole app."),
               ("La fenêtre de mHAZE a la taille de son contenu : le bouton vert est inactif.",
                "The mHAZE window fits its content, so the green button is disabled.")]), S)

S = ("Licence et soutien", "License and support")
d.chapter(4, S)
d.add(title(S, ("Libre et gratuit", "Free and open source")) +
      identity("mHAZE fait partie du DESKTOP MAC TOOLKIT.", "mHAZE is part of the DESKTOP MAC TOOLKIT.") +
      text(["mHAZE est publié sous <b>licence MIT</b>, en l'état et sans garantie. Le code source est sur <b>github.com/starbudweiser/mHAZE</b>.",
            "L'idée vient de HazeOver, une appli de Maxim Ananov. Le code est entièrement nouveau et les deux projets n'ont aucun lien."],
           ["mHAZE is released under the <b>MIT License</b>, as is and without warranty. The source code is at <b>github.com/starbudweiser/mHAZE</b>.",
            "The idea comes from HazeOver, an app by Maxim Ananov. All of the code is new and the two projects are not affiliated."], tags=True) +
      note(("<b>♥ Soutenir le projet</b> : facultatif, aucune fonction n'est bloquée. Lien dans « À propos » : github.com/sponsors/starbudweiser.",
            "<b>♥ Support the project</b>: optional, no feature is locked. Link in About: github.com/sponsors/starbudweiser.")), S)
