from socle_pdf import *
d = Doc("conception", ("Conception", "Design"), "cover-conception.jpg")
d.cover(("Pourquoi mHAZE existe, comment le voile fonctionne et ce qui a été vérifié.", "Why mHAZE exists, how the veil works and what has been tested."))
d.toc()
S = ("L'idée", "The idea")
d.opener(1, S, ("Sur un grand écran, dix fenêtres se disputent le regard. mHAZE baisse la lumière sur toutes, sauf celle où vous travaillez.", "On a large display, ten windows compete for attention. mHAZE turns the light down on all of them except the one you are working in."), "ch-idee.jpg", ("Chapitre 1", "Chapter 1"))
d.add(title(S, ("Un voile, une fenêtre nette", "One veil, one clear window"))
  + text(["mHAZE s'inspire de HazeOver, une appli de Maxim Ananov. Le code est entièrement nouveau et les deux projets n'ont aucun lien.", "L'appli reste dans la barre des menus. Elle pose un voile sombre juste derrière la fenêtre active et le déplace quand vous changez de fenêtre."],
         ["mHAZE takes its idea from HazeOver, an app by Maxim Ananov. All of the code is new and the two projects are not affiliated.", "The app lives in the menu bar. It puts a dark veil right behind the active window and moves it when you switch windows."], lead=True, tags=True)
  + table((["Demande", "Réponse"], ["Need", "Answer"]), [
    (["Ne pas gêner", "Le voile laisse passer les clics et ne prend jamais le focus"], ["Stay out of the way", "The veil lets clicks through and never takes focus"]),
    (["S'effacer quand il faut", "Rien sur le bureau, en plein écran, dans Mission Control ou avec une appli de la liste de pause"], ["Step aside when needed", "Nothing on the desktop, in full screen, in Mission Control or with an app from the pause list"]),
    (["Rester léger", "Moins de 0,5 % de processeur et environ 20 Mo de mémoire, mesurés avec deux écrans"], ["Stay light", "Less than 0.5% of CPU and about 20 MB of memory, measured with two displays"]),
    (["Respecter la vie privée", "Aucune autorisation obligatoire ; seule la recherche de mises à jour utilise Internet"], ["Respect privacy", "No required permission; only the update check uses the Internet"])]), S)
S = ("La technique", "How it works")
d.opener(2, S, ("Un panneau transparent par écran, rangé au bon étage dans la pile des fenêtres.", "One transparent panel per display, placed at the right level in the window stack."), "ch-pile.jpg", ("Chapitre 2", "Chapter 2"), right=True)
d.add(title(S, ("Du changement de fenêtre au fondu", "From window switch to fade"))
  + steps([("macOS signale un changement d'appli, de bureau ou d'écran. Un clic déclenche aussi une vérification, et une relecture de secours a lieu chaque seconde (toutes les trois secondes si le contrôle du Mac est autorisé).", "macOS reports a change of app, desktop or display. A click also triggers a check, and a fallback check runs every second (every three seconds when control of the Mac is allowed)."),
           ("mHAZE lit la liste des fenêtres : leur ordre, leur place et l'appli qui les possède. Il ne lit ni leur titre ni leur contenu.", "mHAZE reads the window list: order, position and owning app. It reads neither their titles nor their contents."),
           ("Le moteur choisit, pour chaque écran, la fenêtre sous laquelle poser le voile.", "For each display, the engine picks the window the veil goes under."),
           ("Un second voile monte sous la nouvelle fenêtre pendant que le premier s'efface. Leur assombrissement cumulé reste constant, donc le fond ne clignote pas.", "A second veil fades in under the new window while the first one fades out. Their combined dimming stays constant, so the background does not flicker.")])
  + note(("Un voile posé pendant le lancement activait mHAZE et volait le focus. Il est donc posé une fois le lancement terminé.", "A veil placed during launch activated mHAZE and stole focus, so it is now placed once launch is over.")), S)
d.add(title(S, ("Ce qui a été vérifié", "What has been tested"))
  + table((["Cas", "Résultat"], ["Case", "Result"]), [
    (["Deux écrans, macOS 27.3", "Un voile par écran, focus inchangé"], ["Two displays, macOS 27.3", "One veil per display, focus unchanged"]),
    (["Bascule entre deux applis", "Fondu relevé pendant l'échange, assombrissement constant"], ["Switching between two apps", "Fade sampled during the switch, constant dimming"]),
    (["Bureau, plein écran, Mission Control", "Voile absent"], ["Desktop, full screen, Mission Control", "No veil"]),
    (["Barre des menus et Dock voilés", "Nets au survol, menu ouvert compris, et au clic sur le bureau"], ["Menu bar and Dock dimmed", "Clear on hover, with a menu open too, and on a desktop click"]),
    (["Stage Manager", "Fenêtre active nette"], ["Stage Manager", "Active window clear"]),
    (["Arrêt brutal", "Aucun voile ne reste"], ["Forced stop", "No veil left behind"])])
  + note(("Pas encore vérifié : un écran branché ou débranché pendant l'utilisation, la veille puis le réveil.", "Not tested yet: plugging or unplugging a display while running, sleep and wake."))
  + identity("Les essais, sauf celui des deux écrans, ont eu lieu dans une machine virtuelle macOS 15.6.", "All tests except the two-display one ran in a macOS 15.6 virtual machine."), S)
