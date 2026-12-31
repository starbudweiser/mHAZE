# mHAZE : architecture

Swift natif (AppKit pour le voile, SwiftUI pour la fenêtre), macOS 14 ou plus, sans dépendance. Identifiant `fr.stephan.mhaze`, version de dev `fr.stephan.mhaze.dev`. Appli de barre des menus, sans icône dans le Dock.

## Modules (`Sources/`)

| Fichier | Rôle |
|---|---|
| `Veil.swift` | Un `NSPanel` par écran : sans bord, transparent aux clics, jamais actif, absent de ⌘Tab et des captures (`sharingType = .none`). Fondu à la fréquence de l'écran, flou facultatif. |
| `FocusWatcher.swift` | Trouve la fenêtre active et prévient quand elle change. |
| `Engine.swift` | Décide : quelles fenêtres restent nettes, sur quels écrans, en pause ou non. Logique pure, testable sans écran. |
| `Config.swift` | Réglages enregistrés en JSON, avec un voile clair et un voile sombre. |
| `Presence.swift` | Icône monochrome : clic (panneau), clic droit (menu), défilement (intensité). Raccourci ⌃⌥⌘H. |
| `Views.swift` | Les écrans de la maquette. |
| `Controls.swift` | Boutons, interrupteur, curseur, choix segmenté. |
| `L10n.swift`, `Fonts.swift`, `About.swift` | 4 langues, police très lisible, À propos. Repris de mMOUSE. |
| `Socle.swift`, `InterfaceZoom.swift`, `Updater.swift`, `UpdaterView.swift` | Modules communs, recopiés à chaque build. |

## Flux

`FocusWatcher` → `Engine` → `Veil`. Les réglages passent par `Config`, observé par les vues et par `Engine`.

## Détection de la fenêtre active

- Sans autorisation : notifications d'activation d'appli, de Space et d'écran, plus une relecture de la liste des fenêtres après un clic et chaque seconde.
- Avec l'accès au Mac, facultatif (`SystemAccess.swift` ; un accès limité à quelques apps sert pour celles-là) : `AXObserver` sur l'appli active, qui signale aussitôt un changement de fenêtre dans la même appli ; relecture toutes les 3 secondes. Aucune relecture en pause ou écran éteint.

## Vérifié sur ce Mac (macOS 27.3, deux écrans, 24/12/2026)

- `order(.below, relativeTo:)` range le voile juste sous une fenêtre d'une autre appli.
- Posé avant la fin du lancement, le voile activait l'appli et volait le focus. Posé après `applicationDidFinishLaunching`, avec un `NSPanel` non activant, il ne le vole plus.

## Vérifié dans la VM macOS 15.6 (24/12/2026)

Fondu entre deux fenêtres (assombrissement cumulé constant), bureau, deux fenêtres d'une même appli, plein écran, Mission Control, Stage Manager, panneau, menu, raccourci, défilement, arrêt brutal, taille du texte et thème changés en direct. Sonde : `dev/tools/sonde.swift`.

## Barre des menus et Dock

`Edges.swift`, option coupée par défaut. Une bande par élément, d'un bord à l'autre de l'écran, sur les écrans où le voile principal est affiché. Elle ne dépend que de la zone utile de l'écran (`visibleFrame`), donc pas de la forme du Dock : une appli ouverte, une autre taille ou un autre côté ne demandent aucun calcul de contour, ni autorisation.

- Niveaux : 26 pour la barre des menus, 21 pour le Dock, donc au-dessus d'eux. Au survol, la bande passe dessous (23 et 19) : l'élément est net et le fond reste voilé.
- Aucun recouvrement : le voile principal s'arrête aux bandes. Superposés, les deux assombriraient et flouteraient deux fois le fond.
- Marge du flou : au-dessus du Dock, la bande dépasse de 2,5 fois le rayon, sans toucher une fenêtre nette. Aucune marge sous la barre des menus, pour ne pas couper les icônes du bureau.
- Survol : écoute des mouvements du pointeur, active seulement avec l'option. Un menu ouvert depuis la bande la garde levée jusqu'à sa fermeture.
- Flou : `edgesBlurred`, oui ou non. Le niveau est toujours celui de l'arrière-plan : deux niveaux différents montrent la limite de la bande. Un fichier de la 1.2.0 avec `edgesBlur` à 0 donne « non ».
- Barre ou Dock masqués automatiquement : pas de bande, ils n'apparaissent qu'au survol.

## Flou

Fonction privée `SLSSetWindowBackgroundBlurRadius`, cherchée à l'exécution : si elle manque, le curseur disparaît. Avec flou, l'assombrissement est porté par l'aplat du panneau et non par l'opacité de la fenêtre, qui mêlerait image nette et image floue. Pendant un échange, les rayons des deux voiles se composent (√(a² + b²)) pour que le flou total reste constant.

## Bureau

Un clic hors de toute fenêtre lève le voile, même si le Finder a des fenêtres ouvertes. Il revient avec une autre appli ou une nouvelle fenêtre du Finder.

## Limites

- « Toute l'appli » garde nettes les fenêtres de l'appli placées devant celles des autres. Une fenêtre passée derrière une autre appli reste voilée.
- La fenêtre a la taille de son contenu : le bouton vert est inactif.
- Pas encore vérifié : écran branché ou débranché en marche, veille puis réveil.

## Hors de la première version

Raccourcis d'Apple, AppleScript, filtres de concentration, Centre de contrôle.
