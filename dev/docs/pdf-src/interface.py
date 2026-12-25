from socle_pdf import *
d = Doc("interface", ("Interface", "Interface"), "cover-bouton.jpg")
d.cover(("La fenêtre, les réglages et l'icône de la barre des menus, commande par commande.", "The window, the settings and the menu bar icon, control by control."))
d.toc()
S = ("La fenêtre", "The window")
d.opener(1, S, ("Tous les réglages du voile tiennent sur une page. Chaque changement se voit aussitôt.", "All veil settings fit on one page. Every change shows at once."), "ch-fenetre.jpg", ("Chapitre 1", "Chapter 1"))
d.add(title(S, ("Atténuation", "Dimming"))
  + shot_marked("main", [(68, 5), (19, 33), (17, 63), (75, 27), (81, 65), (38, 84), (28, 91)], [
    ("Active le voile ou le met en pause.", "Turns the veil on or pauses it."),
    ("Intensité, flou et durée du fondu.", "Intensity, blur and fade duration."),
    ("Cinq couleurs de voile.", "Five veil colors."),
    ("Fenêtres et écrans qui restent nets.", "Windows and displays that stay clear."),
    ("Applis avec lesquelles le voile disparaît.", "Apps that make the veil go away."),
    ("Voile aussi la barre des menus et le Dock.", "Dims the menu bar and the Dock too."),
    ("Raccourci : cliquer pour en choisir un autre.", "Shortcut: click to choose another one.")]), S)
d.add(title(S, ("Un voile clair, un voile sombre", "A light veil and a dark veil"))
  + shot("split", ("Avec les réglages séparés, le choix Clair ou Sombre indique quel voile vous réglez.", "With separate settings, the Light or Dark choice shows which veil you are editing."), width="112mm")
  + text("mHAZE applique le voile qui correspond à l'apparence du Mac et en change avec elle.", "mHAZE applies the veil that matches the Mac's appearance and switches with it."), S)
d.add(title(S, ("Réglages", "Settings"))
  + shot("settings", ("Démarrage, accessibilité, apparence, langue, textes et mises à jour.", "Login, accessibility, appearance, language, text and updates."), width="112mm")
  + text("La taille du texte agit sur les textes seuls, celle de l'interface agrandit toute la fenêtre (⌥ + et ⌥ −).", "Text size only affects text; interface size enlarges the whole window (⌥ + and ⌥ −)."), S)
S = ("L'icône", "The icon")
d.opener(2, S, ("Au quotidien, l'icône de la barre des menus suffit.", "Day to day, the menu bar icon is all you need."), "ch-icone.jpg", ("Chapitre 2", "Chapter 2"), right=True)
d.add(title(S, ("Panneau et menu", "Panel and menu"))
  + shot("panel", ("Un clic ouvre le panneau.", "One click opens the panel."), width="82mm")
  + table((["Geste sur l'icône", "Effet"], ["Gesture on the icon", "Effect"]), [
    (["Clic", "Panneau : pause, intensité, réglages, quitter"], ["Click", "Panel: pause, intensity, settings, quit"]),
    (["Clic droit", "Menu : pause, exclure l'appli active, réglages, mise à jour, À propos"], ["Right-click", "Menu: pause, exclude the active app, settings, update, About"]),
    (["Défilement", "Change l'intensité"], ["Scroll", "Changes the intensity"])]), S)
d.add(title(S, ("Accueil et À propos", "Welcome and About"))
  + shot("hello", ("Au premier lancement, une bulle montre où se trouve l'icône.", "On first launch, a bubble shows where the icon is."), width="82mm")
  + shot("about", ("À propos s'ouvre par un clic droit sur l'icône.", "About opens with a right-click on the icon."), width="72mm"), S)
