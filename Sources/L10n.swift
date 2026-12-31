// mHAZE — textes de l'interface : une seule table, quatre langues (fr rédigé en premier, en, es, it).
import Foundation

enum L {
    static let codes = ["fr", "en", "es", "it"]
    nonisolated(unsafe) static var code = detect()
    static func detect() -> String {
        if let forced = ProcessInfo.processInfo.environment["MHAZE_LANG"], codes.contains(forced) { return forced }
        return Locale.preferredLanguages.lazy.map { String($0.prefix(2)) }.first { codes.contains($0) } ?? "en"
    }
    static func force(_ choice: String) { code = codes.contains(choice) ? choice : detect() }
    static func num(_ v: Double) -> String { String(format: "%.1f", locale: Locale(identifier: code), v) }
    static func t(_ key: String, _ args: CVarArg...) -> String {
        guard let row = table[key], let i = codes.firstIndex(of: code) else { return key }
        return args.isEmpty ? row[i] : String(format: row[i], arguments: args)
    }
    static func problems() -> [String] { table.filter { $0.value.count != 4 || $0.value.contains(where: \.isEmpty) }.map(\.key).sorted() }

    // [fr, en, es, it]
    static let table: [String: [String]] = [
        "state.on": ["Actif", "On", "Activo", "Attivo"],
        "state.off": ["En pause", "Paused", "En pausa", "In pausa"],
        "main.title": ["Atténuation", "Dimming", "Atenuación", "Attenuazione"],
        "main.sub": ["Le voile se pose derrière la fenêtre active.", "The veil sits behind the active window.", "El velo se coloca detrás de la ventana activa.", "Il velo si posa dietro la finestra attiva."],
        "main.reset": ["Rétablir", "Reset", "Restablecer", "Ripristina"],
        "main.resetHelp": ["Remet le voile et le choix des fenêtres comme au départ", "Puts the veil and the window choices back to their defaults", "Devuelve el velo y las ventanas a sus valores iniciales", "Riporta il velo e la scelta delle finestre ai valori iniziali"],
        "settings": ["Réglages", "Settings", "Ajustes", "Impostazioni"],
        "done": ["Terminé", "Done", "Listo", "Fine"],
        "veil.title": ["Voile", "Veil", "Velo", "Velo"],
        "veil.intensity": ["Intensité", "Intensity", "Intensidad", "Intensità"],
        "edges.title": ["Barre des menus et Dock", "Menu bar and Dock", "Barra de menús y Dock", "Barra dei menu e Dock"],
        "edges.sub": ["Voilés aussi, nets au survol", "Dimmed too, clear on hover", "También atenuados, nítidos al pasar el puntero", "Velati anch'essi, nitidi al passaggio del puntatore"],
        "edges.blur": ["Les flouter comme l'arrière-plan", "Blur them like the background", "Desenfocarlos como el fondo", "Sfocali come lo sfondo"],
        "veil.blur": ["Flou de l'arrière-plan", "Background blur", "Desenfoque del fondo", "Sfocatura dello sfondo"],
        "veil.none": ["Aucun", "None", "Ninguno", "Nessuna"],
        "veil.duration": ["Durée du fondu", "Fade duration", "Duración del fundido", "Durata dissolvenza"],
        "veil.instant": ["Immédiat", "Instant", "Inmediato", "Immediata"],
        "veil.color": ["Couleur", "Color", "Color", "Colore"],
        "color.black": ["Noir", "Black", "Negro", "Nero"],
        "color.night": ["Bleu nuit", "Midnight blue", "Azul noche", "Blu notte"],
        "color.brown": ["Brun", "Brown", "Marrón", "Marrone"],
        "color.gray": ["Gris", "Gray", "Gris", "Grigio"],
        "color.cream": ["Crème", "Cream", "Crema", "Crema"],
        "split.title": ["Réglages propres au mode sombre", "Separate dark mode settings", "Ajustes propios del modo oscuro", "Impostazioni per il modo scuro"],
        "split.sub": ["Un voile pour le jour, un pour la nuit", "One veil for day, one for night", "Un velo de día y otro de noche", "Un velo di giorno, uno di notte"],
        "shortcut": ["Raccourci", "Shortcut", "Atajo", "Scorciatoia"],
        "shortcut.help": ["Clique pour en choisir un autre", "Click to choose another one", "Haz clic para elegir otro", "Fai clic per sceglierne un altro"],
        "shortcut.type": ["Tape-le…", "Type it…", "Pulsa…", "Premi…"],
        "shortcut.taken": ["Déjà pris par une autre appli", "Already used by another app", "Ya lo usa otra aplicación", "Già usata da un'altra app"],
        "sharp.title": ["Ce qui reste net", "What stays clear", "Lo que queda nítido", "Cosa resta nitido"],
        "sharp.windows": ["Fenêtres", "Windows", "Ventanas", "Finestre"],
        "sharp.one": ["La fenêtre active", "Active window", "Ventana activa", "Finestra attiva"],
        "sharp.app": ["Toute l'appli", "Whole app", "Toda la app", "Tutta l'app"],
        "sharp.appHelp": ["Les fenêtres de l'appli placées devant celles des autres", "The app's windows that sit in front of other apps", "Las ventanas de la app situadas delante de las demás", "Le finestre dell'app davanti a quelle delle altre"],
        "sharp.screens": ["Écrans", "Displays", "Pantallas", "Schermi"],
        "sharp.each": ["Une par écran", "One per display", "Una por pantalla", "Una per schermo"],
        "sharp.only": ["Écran actif", "Active display", "Pantalla activa", "Schermo attivo"],
        "pause.title": ["En pause avec ces applis", "Paused with these apps", "En pausa con estas apps", "In pausa con queste app"],
        "pause.add": ["Ajouter", "Add", "Añadir", "Aggiungi"],
        "pause.other": ["Autre appli…", "Other app…", "Otra app…", "Altra app…"],
        "pause.remove": ["Retirer %@", "Remove %@", "Quitar %@", "Rimuovi %@"],
        "pause.none": ["Aucune appli pour l'instant.", "No apps yet.", "Ninguna app por ahora.", "Nessuna app per ora."],
        "pause.hint": ["Le voile disparaît tant que l'une d'elles est au premier plan.", "The veil goes away while one of them is in front.", "El velo desaparece mientras una de ellas está delante.", "Il velo scompare finché una di loro è in primo piano."],
        "set.login": ["Ouvrir au démarrage du Mac", "Open at login", "Abrir al iniciar sesión", "Apri all'avvio del Mac"],
        "set.ax": ["Contrôle du Mac", "Control of the Mac", "Control del Mac", "Controllo del Mac"],
        "set.axHint": ["facultatif : suivi immédiat des fenêtres", "optional: follows windows at once", "opcional: sigue las ventanas al instante", "facoltativo: segue subito le finestre"],
        "access.why": ["Sans elle, mHAZE met jusqu'à une seconde à suivre un changement de fenêtre dans une même appli.", "Without it, mHAZE takes up to a second to follow a change of window within the same app.", "Sin él, mHAZE tarda hasta un segundo en seguir un cambio de ventana dentro de una misma app.", "Senza, mHAZE impiega fino a un secondo a seguire un cambio di finestra nella stessa app."],
        "set.granted": ["Autorisée", "Allowed", "Permitida", "Consentita"],
        "set.grant": ["Autoriser", "Allow", "Permitir", "Consenti"],
        "set.theme": ["Apparence", "Appearance", "Apariencia", "Aspetto"],
        "theme.light": ["Clair", "Light", "Claro", "Chiaro"],
        "theme.dark": ["Sombre", "Dark", "Oscuro", "Scuro"],
        "theme.auto": ["Auto", "Auto", "Auto", "Auto"],
        "set.language": ["Langue", "Language", "Idioma", "Lingua"],
        "set.langAuto": ["Celle du Mac", "Same as Mac", "La del Mac", "Quella del Mac"],
        "set.legible": ["Police très lisible", "Highly legible font", "Tipografía muy legible", "Carattere molto leggibile"],
        "set.text": ["Taille du texte", "Text size", "Tamaño del texto", "Dimensione del testo"],
        "set.zoom": ["Taille de l'interface", "Interface size", "Tamaño de la interfaz", "Dimensione interfaccia"],
        "set.auto": ["Installer les mises à jour automatiquement", "Install updates automatically", "Instalar actualizaciones automáticamente", "Installa aggiornamenti automaticamente"],
        "set.version": ["Version %@", "Version %@", "Versión %@", "Versione %@"],
        "set.check": ["Rechercher", "Check now", "Buscar", "Cerca"],
        "menu.pause": ["Mettre en pause", "Pause", "Poner en pausa", "Metti in pausa"],
        "menu.resume": ["Reprendre", "Resume", "Reanudar", "Riprendi"],
        "menu.exclude": ["Exclure %@", "Exclude %@", "Excluir %@", "Escludi %@"],
        "menu.include": ["Ne plus exclure %@", "Stop excluding %@", "Dejar de excluir %@", "Non escludere più %@"],
        "menu.open": ["Ouvrir mHAZE", "Open mHAZE", "Abrir mHAZE", "Apri mHAZE"],
        "menu.update": ["Rechercher une mise à jour", "Check for updates", "Buscar actualizaciones", "Cerca aggiornamenti"],
        "menu.about": ["À propos de mHAZE", "About mHAZE", "Acerca de mHAZE", "Informazioni su mHAZE"],
        "menu.quit": ["Quitter mHAZE", "Quit mHAZE", "Salir de mHAZE", "Esci da mHAZE"],
        "menu.hide": ["Masquer mHAZE", "Hide mHAZE", "Ocultar mHAZE", "Nascondi mHAZE"],
        "menu.view": ["Présentation", "View", "Visualización", "Vista"],
        "menu.zoomIn": ["Agrandir", "Zoom In", "Ampliar", "Ingrandisci"],
        "menu.zoomOut": ["Réduire l'interface", "Zoom Out", "Reducir", "Riduci"],
        "menu.zoomReset": ["Taille réelle", "Actual Size", "Tamaño real", "Dimensioni reali"],
        "menu.window": ["Fenêtre", "Window", "Ventana", "Finestra"],
        "menu.minimize": ["Placer dans le Dock", "Minimize", "Minimizar", "Contrai"],
        "menu.close": ["Fermer", "Close", "Cerrar", "Chiudi"],
        "quit": ["Quitter", "Quit", "Salir", "Esci"],
        "hello.title": ["mHAZE est en marche", "mHAZE is running", "mHAZE está en marcha", "mHAZE è in funzione"],
        "hello.text": ["Clique sur cette icône pour régler le voile, ou fais défiler dessus pour changer l'intensité.", "Click this icon to set the veil, or scroll over it to change the intensity.", "Haz clic en este icono para ajustar el velo, o desplázate sobre él para cambiar la intensidad.", "Fai clic su questa icona per regolare il velo, o scorri sopra per cambiare l'intensità."],
        "hello.ok": ["Compris", "Got it", "Entendido", "Ho capito"],
        "icon.help": ["mHAZE : %d %%", "mHAZE: %d%%", "mHAZE: %d %%", "mHAZE: %d%%"],
        "about.version": ["Version %@ (%@)", "Version %@ (%@)", "Versión %@ (%@)", "Versione %@ (%@)"],
        "about.tagline": ["Assombrit tout, sauf la fenêtre où tu travailles.", "Dims everything except the window you are working in.", "Oscurece todo menos la ventana en la que trabajas.", "Scurisce tutto tranne la finestra in cui lavori."],
        "about.license": ["Licence MIT. © 2026 Starbudweiser.", "MIT License. © 2026 Starbudweiser.", "Licencia MIT. © 2026 Starbudweiser.", "Licenza MIT. © 2026 Starbudweiser."],
        "about.disclaimer": ["Fourni en l'état, sans garantie.", "Provided as is, without warranty.", "Se proporciona tal cual, sin garantía.", "Fornito così com'è, senza garanzia."],
        "about.credit": ["Inspiré de HazeOver, sans lien avec son auteur.", "Inspired by HazeOver, not affiliated with its author.", "Inspirado en HazeOver, sin relación con su autor.", "Ispirato a HazeOver, senza legami con il suo autore."],
        "about.support": ["Soutenir le projet", "Support the project", "Apoyar el proyecto", "Sostieni il progetto"],
    ]
}
