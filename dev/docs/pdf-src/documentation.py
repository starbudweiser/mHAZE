from socle_pdf import *
d = Doc("documentation", ("Documentation", "User guide"), "cover-documentation.jpg")
d.cover(("Installer mHAZE, le régler et résoudre les questions courantes.", "Install mHAZE, set it up and solve common questions."))
d.toc()
S = ("Débuter", "Getting started")
d.opener(1, S, ("Ouvrir l'appli, valider l'accueil, régler l'intensité.", "Open the app, confirm the welcome bubble, set the intensity."), "ch-debut.jpg", ("Chapitre 1", "Chapter 1"))
d.add(title(S, ("Premier lancement", "First launch"))
  + steps([("Ouvrez mHAZE. Le voile apparaît derrière la fenêtre active et une bulle montre l'icône.", "Open mHAZE. The veil appears behind the active window and a bubble points to the icon."),
           ("Choisissez si l'appli s'ouvre au démarrage du Mac, puis cliquez sur « Compris ».", "Choose whether the app opens at login, then click Got it."),
           ("Faites défiler sur l'icône jusqu'à l'intensité qui vous convient.", "Scroll over the icon until the intensity suits you."),
           ("Pour le reste, cliquez sur l'icône, puis sur « Réglages ».", "For everything else, click the icon, then Settings.")])
  + note(("mHAZE demande macOS 14 ou une version plus récente. Aucune autorisation n'est nécessaire pour commencer.", "mHAZE needs macOS 14 or later. No permission is required to get started.")), S)
S = ("Au quotidien", "Everyday use")
d.opener(2, S, ("Les bons réglages selon votre façon de travailler, et les réponses aux questions courantes.", "Settings that fit the way you work, and answers to common questions."), "ch-usage.jpg", ("Chapitre 2", "Chapter 2"), right=True)
d.add(title(S, ("Choisir ce qui reste net", "Choosing what stays clear"))
  + cards([("La fenêtre active", "Une seule fenêtre reste nette.", "Active window", "Only one window stays clear."),
           ("Toute l'appli", "Les fenêtres de l'appli placées devant celles des autres restent nettes. Une fenêtre passée derrière une autre appli reste voilée.", "Whole app", "The app's windows that sit in front of other apps stay clear. A window that is behind another app stays dimmed."),
           ("Une par écran", "Chaque écran garde sa fenêtre du dessus.", "One per display", "Each display keeps its top window."),
           ("Écran actif", "Les autres écrans sont entièrement voilés : on voit où l'on tape.", "Active display", "The other displays are fully dimmed, so you can see where you are typing.")]), S)
d.add(title(S, ("Aller plus loin", "Going further"))
  + h3(("Flouter l'arrière-plan", "Blurring the background"))
  + text("Le curseur « Flou de l'arrière-plan » rend illisible ce qui se trouve derrière. Il est à zéro au départ et se combine avec l'intensité ; avec une intensité nulle, le fond est flou sans être assombri.", "The Background blur slider makes what is behind unreadable. It starts at zero and combines with the intensity; at zero intensity, the background is blurred without being dimmed.")
  + h3(("Voiler la barre des menus et le Dock", "Dimming the menu bar and the Dock"))
  + text("Activez « Barre des menus et Dock » dans la fenêtre. Chacun redevient net quand le pointeur passe dessus, et tout s'éclaire quand vous cliquez sur le bureau. Autorisez l'accessibilité pour que le voile suive le contour du Dock ; sinon il couvre toute la bande du bas de l'écran.", "Turn on Menu bar and Dock in the window. Each one clears while the pointer is over it, and everything clears when you click the desktop. Allow Accessibility so the veil follows the outline of the Dock; otherwise it covers the whole strip at the bottom of the display.")
  + h3(("Mettre en pause avec une appli", "Pausing with an app"))
  + text("Pour l'étalonnage, la vidéo ou une présentation, ajoutez l'appli à la liste de pause. Le plus rapide : clic droit sur l'icône pendant qu'elle est active, puis « Exclure ».", "For color grading, video or a presentation, add the app to the pause list. The quickest way is to right-click the icon while that app is active, then choose Exclude."), S)
d.add(title(S, ("Questions courantes", "Common questions"))
  + table((["Question", "Réponse"], ["Question", "Answer"]), [
    (["Le voile tarde quand je passe d'une fenêtre à l'autre au clavier.", "Autorisez l'accessibilité dans les réglages. Sans elle, le délai peut dépasser une seconde."], ["The veil lags when I switch windows with the keyboard.", "Allow Accessibility in Settings. Without it, the delay can exceed one second."]),
    (["Tout redevient clair sur le bureau.", "C'est voulu : aucune fenêtre n'est active."], ["Everything clears on the desktop.", "This is intended: no window is active."]),
    (["Le voile n'apparaît pas dans mes captures d'écran.", "Il demande à macOS de l'en exclure."], ["The veil is missing from my screenshots.", "It asks macOS to leave it out of them."]),
    (["Le raccourci ne répond pas.", "Une autre appli l'utilise sans doute. Cliquez dessus dans la fenêtre pour en choisir un autre."], ["The shortcut does nothing.", "Another app probably uses it. Click it in the window to choose another one."]),
    (["Où sont mes réglages ?", "Dans <code>~/Library/Application Support/mHAZE</code>."], ["Where are my settings?", "In <code>~/Library/Application Support/mHAZE</code>."])])
  + identity("Appli gratuite, licence MIT. Pour soutenir le projet : github.com/sponsors/starbudweiser", "Free app, MIT License. To support the project: github.com/sponsors/starbudweiser"), S)
