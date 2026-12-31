# mHAZE : guide utilisateur

Version 1.2.1 · macOS 14 ou plus récent · DESKTOP MAC TOOLKIT

mHAZE est une appli de barre des menus qui assombrit tout ce qui se trouve derrière la fenêtre où vous travaillez. Elle n'a pas d'icône dans le Dock.

![La fenêtre de mHAZE](img/main-fr.png)

## Installer

1. Téléchargez `mHAZE.zip` depuis la [dernière version sur GitHub](https://github.com/starbudweiser/mHAZE/releases/latest).
2. Décompressez l'archive et placez `mHAZE.app` dans votre dossier Applications.
3. Ouvrez l'appli. Le voile apparaît derrière la fenêtre active et une bulle montre l'icône.
4. Choisissez si mHAZE s'ouvre au démarrage du Mac, puis cliquez sur « Compris ».

Aucune autorisation n'est nécessaire.

## L'icône de la barre des menus

| Geste | Effet |
|---|---|
| Faire défiler | Change l'intensité du voile |
| Clic | Ouvre un panneau : pause, intensité, réglages, quitter |
| Clic droit (ou ⌃ clic) | Ouvre le menu : pause, exclure l'appli active, ouvrir mHAZE, réglages, mise à jour, À propos, quitter |

Le raccourci ⌃⌥⌘H met le voile en pause et le rétablit, même sans fenêtre ouverte.

Ouvrir de nouveau mHAZE depuis le Finder affiche sa fenêtre.

## Régler le voile

- **Intensité** : de 0 à 100 % (45 % au départ).
- **Flou de l'arrière-plan** : à zéro au départ. Avec une intensité nulle, le fond est flou sans être assombri.
- **Durée du fondu** : de 0 (immédiat) à 5 secondes.
- **Couleur** : noir, bleu nuit, brun, gris ou crème.
- **Réglages propres au mode sombre** : deux voiles, un pour l'apparence claire et un pour l'apparence sombre. Celui qui correspond à l'apparence du Mac s'applique. Le choix « Clair » ou « Sombre » indique celui que vous réglez.
- **Barre des menus et Dock** : les voile aussi. Chacun redevient net au survol, et les deux quand vous cliquez sur le bureau. L'interrupteur du dessous les floute comme l'arrière-plan.

Le bouton « Rétablir » remet à leur valeur de départ le voile affiché, le choix des fenêtres et les options de la barre des menus et du Dock. La liste de pause et le raccourci sont conservés.

## Choisir ce qui reste net

- **La fenêtre active** : une seule fenêtre.
- **Toute l'appli** : les fenêtres de l'appli placées devant celles des autres. Une fenêtre passée derrière une autre appli reste voilée.
- **Une par écran** : chaque écran garde sa fenêtre du dessus.
- **Écran actif** : les autres écrans sont entièrement voilés.

## Mettre en pause avec certaines applis

Le voile disparaît tant qu'une appli de la liste est au premier plan. Ajoutez-la avec « Ajouter » (applis ouvertes, ou « Autre appli… »), ou par un clic droit sur l'icône pendant qu'elle est active, puis « Exclure ». DaVinci Resolve et mTHEATER sont proposés au départ s'ils sont installés.

Le voile disparaît aussi sur le bureau, en plein écran et dans Mission Control. Sur le bureau, il revient quand vous passez à une autre appli ou ouvrez une fenêtre du Finder.

## Changer le raccourci

Cliquez sur le raccourci dans la fenêtre, puis tapez la nouvelle combinaison. Elle doit contenir ⌘, ⌃ ou ⌥. Échap annule. Si une autre appli l'utilise déjà, mHAZE le signale.

## Réglages de l'appli

Le bouton « Réglages » de la fenêtre regroupe l'ouverture au démarrage, le contrôle du Mac, l'apparence (clair, sombre, auto), la langue (français, anglais, espagnol, italien), la police très lisible, la taille du texte (100 à 150 %), la taille de l'interface (90 à 150 %, ou ⌥ + et ⌥ −) et les mises à jour.

![Les réglages](img/settings-fr.png)

Les mises à jour s'installent automatiquement tant que l'interrupteur correspondant est activé. « Rechercher » lance une vérification.

## Questions courantes

**Le voile tarde quand je change de fenêtre au clavier.** Sans l'autorisation de contrôler le Mac, un passage d'une fenêtre à l'autre dans la même appli peut prendre environ une seconde. Pour un suivi immédiat, cliquez sur « Autoriser » dans les réglages. Avec macOS 27.3 ou plus récent, mHAZE affiche la marche à suivre à côté de Réglages Système. Cette autorisation est facultative.

**Le flou a disparu des réglages.** Il repose sur une interface privée de macOS qu'une mise à jour du système peut retirer. Le reste de l'appli continue de fonctionner.

**Où sont mes réglages ?** Dans `~/Library/Application Support/mHAZE/config.json`. Un fichier illisible est copié sous le nom `config-illisible.json`, puis l'appli repart de ses valeurs par défaut.

## Désinstaller

Coupez « Ouvrir au démarrage du Mac », quittez mHAZE, mettez l'appli à la corbeille et, si vous le souhaitez, le dossier `~/Library/Application Support/mHAZE`.

## Licence et soutien

Licence MIT, © 2026 Starbudweiser. Fourni en l'état, sans garantie. Inspiré de HazeOver, sans code commun ni lien avec son auteur. L'appli est gratuite ; vous pouvez [soutenir le projet](https://github.com/sponsors/starbudweiser).
