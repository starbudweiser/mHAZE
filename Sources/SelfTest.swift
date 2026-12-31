// mHAZE — essais automatiques (`--selftest`) et captures hors écran (`--capture`).
import AppKit
import SwiftUI

@MainActor
enum SelfTest {
    static func run() -> Int32 {
        var failed = 0
        func check(_ name: String, _ ok: Bool) { print(ok ? "  ok  \(name)" : "ÉCHEC \(name)"); if !ok { failed += 1 } }
        let a = Display(id: 1, frame: CGRect(x: 0, y: 0, width: 1000, height: 800)), b = Display(id: 2, frame: CGRect(x: 1000, y: 0, width: 1000, height: 800))
        func w(_ id: Int, _ pid: Int32, _ x: CGFloat, _ y: CGFloat = 100, _ wd: CGFloat = 400, _ h: CGFloat = 300) -> Win { Win(id: id, pid: pid, frame: CGRect(x: x, y: y, width: wd, height: h)) }
        func plan(_ ws: [Win], front: Int32 = 1, finder: Bool = false, paused: Bool = false, whole: Bool = false, each: Bool = true, displays: [Display]? = nil) -> [UInt32: Placement] {
            Engine.plan(.init(windows: ws, displays: displays ?? [a, b], front: front, frontIsFinder: finder, paused: paused, wholeApp: whole, perScreen: each))
        }
        let ws = [w(10, 1, 50), w(11, 1, 80), w(12, 2, 120), w(13, 1, 200), w(20, 3, 1100), w(21, 3, 1200)]
        check("fenêtre active seule", plan(ws)[1] == .below(10))
        check("une par écran", plan(ws)[2] == .below(20))
        check("écran actif seulement", plan(ws, each: false)[2] == .top)
        check("écran vide, écran actif seulement", plan([w(10, 1, 50)], each: false)[2] == .top)
        check("écran vide, une par écran", plan([w(10, 1, 50)])[2] == .hidden)
        check("toute l'appli : fenêtres de devant", plan(ws, whole: true)[1] == .below(11))
        check("en pause", plan(ws, paused: true) == [1: .hidden, 2: .hidden])
        check("bureau", plan(ws, front: 99, finder: true) == [1: .hidden, 2: .hidden])
        check("bureau, Finder avec des fenêtres", Engine.plan(.init(windows: ws, displays: [a, b], front: 1, frontIsFinder: true, desktop: true, paused: false, wholeApp: false, perScreen: true)) == [1: .hidden, 2: .hidden])
        check("Finder actif, ses fenêtres derrière", plan(ws, front: 2, finder: true)[1] == .hidden)
        check("Finder actif, sa fenêtre devant", plan(ws, front: 1, finder: true)[1] == .below(10))
        let area = [CGRect(x: 0, y: 25, width: 1000, height: 700)]
        check("clic sur le bureau", Engine.hitsDesktop(CGPoint(x: 900, y: 600), windows: ws, area: area))
        check("clic sur une fenêtre", !Engine.hitsDesktop(CGPoint(x: 100, y: 200), windows: ws, area: area))
        check("clic sur la barre des menus", !Engine.hitsDesktop(CGPoint(x: 900, y: 10), windows: ws, area: area))
        check("appli sans fenêtre : pas de clignotement", plan(ws, front: 99)[1] == .below(10))
        check("aucune fenêtre", plan([]) == [1: .hidden, 2: .hidden])
        check("plein écran", plan([w(10, 1, 0, 0, 1000, 800), w(12, 2, 50)])[1] == .hidden)
        check("feuille et sa fenêtre", plan([w(9, 1, 150, 100, 200, 100), w(10, 1, 50)])[1] == .below(10))
        check("petite fenêtre indépendante", plan([w(9, 1, 60, 100, 200, 100), w(10, 1, 50)])[1] == .below(9))
        check("fenêtre à cheval", plan([w(10, 1, 800), w(20, 3, 1300)])[2] == .below(10))
        check("fenêtre active derrière une autre", plan([w(12, 2, 120), w(10, 1, 50)])[1] == .below(10))
        let c = try? JSONDecoder().decode(Config.self, from: Data(##"{"enabled":false,"theme":"inconnu","dark":{"intensity":70,"duration":1,"color":"#1b2a41"}}"##.utf8))
        check("réglages partiels", c?.enabled == false && c?.theme == .auto && c?.dark.intensity == 70 && c?.perScreen == true)
        let odd = try? JSONDecoder().decode(Config.self, from: Data(##"{"textScale":9,"zoom":-3,"dark":{"intensity":900,"duration":-2,"color":"rouge"}}"##.utf8))
        check("réglages sans flou (version précédente)", c?.dark.blur == 0 && c?.dark.color == "#1b2a41")
        check("réglages hors limites", odd?.textScale == 1 && odd?.zoom == 1 && odd?.dark == VeilStyle(intensity: 100, duration: 0, color: "#000000"))
        func edges(_ s: String) -> Bool? { (try? JSONDecoder().decode(Config.self, from: Data(s.utf8)))?.edgesBlurred }
        check("flou de la barre et du Dock", edges(##"{"edges":true,"edgesBlur":15}"##) == true && edges(##"{"edges":true,"edgesBlur":0}"##) == false
            && edges(##"{"edges":true}"##) == true && edges(##"{"edgesBlur":0}"##) == true && edges(##"{"edges":true,"edgesBlurred":false}"##) == false)
        check("réglages aller-retour", (try? JSONDecoder().decode(Config.self, from: JSONEncoder().encode(Config()))) == Config())
        let scr = CGRect(x: 0, y: 0, width: 3440, height: 1440), vis = CGRect(x: 0, y: 83, width: 3440, height: 1326)
        let z = EdgeZone.zones(screen: scr, visible: vis)
        check("barre et Dock : bandes", z.map(\.frame) == [CGRect(x: 0, y: 1409, width: 3440, height: 31), CGRect(x: 0, y: 0, width: 3440, height: 83)] && EdgeZone.trimmed(scr, z) == CGRect(x: 0, y: 83, width: 3440, height: 1326))
        let near = EdgeZone.zones(screen: scr, visible: vis, spread: 40, sharp: [CGRect(x: 300, y: 98, width: 800, height: 1311)])
        check("marge du flou, sans toucher la fenêtre nette", near.map(\.frame) == [CGRect(x: 0, y: 1409, width: 3440, height: 31), CGRect(x: 0, y: 0, width: 3440, height: 98)]
            && EdgeZone.trimmed(scr, near) == CGRect(x: 0, y: 98, width: 3440, height: 1311) && near[1].hover.maxY == 84)
        for (name, v) in [("gauche", CGRect(x: 70, y: 0, width: 3370, height: 1409)), ("droite", CGRect(x: 0, y: 0, width: 3370, height: 1409))] {
            let z = EdgeZone.zones(screen: scr, visible: v, spread: 20), t = EdgeZone.trimmed(scr, z), all = z.map(\.frame) + [t]
            check("Dock à \(name)", z.count == 2 && all.reduce(0) { $0 + $1.width * $1.height } == scr.width * scr.height)
        }
        check("barre et Dock masqués", EdgeZone.zones(screen: scr, visible: scr).isEmpty)
        check("fenêtres nettes", Engine.sharp([1: .below(11), 2: .top], ws) == [1: [ws[0].frame, ws[1].frame]])
        check("aucune marge sous la barre", EdgeZone.zones(screen: scr, visible: vis, spread: 40)[0].frame.height == 31)
        // Saisie d'un raccourci : l'ancien est retiré, puis remis. Combinaison rare, pour ne gêner aucune appli.
        Model.shared.preview = true
        Model.shared.config.shortcut = Shortcut(keyCode: 105, modifiers: 0x1B00, label: "⌃⌥⇧⌘F13")
        _ = HotKey.register(Model.shared.config.shortcut)
        Model.shared.recording = true
        check("saisie : ancien raccourci retiré", !HotKey.isActive)
        Model.shared.recording = false
        check("saisie finie : raccourci remis", HotKey.isActive)
        HotKey.suspend()
        Model.shared.config = Config()
        check("textes complets : \(L.problems())", L.problems().isEmpty)
        SystemAccess.setUp(lang: { L.code }, why: L.table["access.why"] ?? [])
        check("marche à suivre de l'autorisation \(SystemAccess.problems())", SystemAccess.problems().isEmpty && SystemAccess.steps().count == 4)
        // Aucun texte à une ligne plus large que sa place, dans les 4 langues et aux 4 tailles.
        let m = Model.shared; m.preview = true; m.config.split = true
        for lang in L.codes { for scale in Sizes.texts { for legible in [false, true] {
            m.config.language = lang; m.config.textScale = scale; m.config.legibleFont = legible
            let s = CGFloat(scale), half = (690 * s - 38) / 2 - 32
            func wide(_ k: String, _ size: CGFloat, _ weight: NSFont.Weight = .regular) -> CGFloat { (L.t(k) as NSString).size(withAttributes: [.font: Fonts.ns(size * s, weight)]).width }
            let seg = (half - 6) / 2 - 12
            for k in ["sharp.one", "sharp.app", "sharp.each", "sharp.only"] where wide(k, 13, .semibold) > seg { check("\(k) \(lang) \(scale) \(legible)", false) }
            if wide("pause.title", 12, .semibold) + 8 + wide("pause.add", 13, .medium) + 26 > half { check("pause.title \(lang) \(scale) \(legible)", false) }
            if wide("set.ax", 13) + 24 + wide("set.axHint", 11.5) + max(wide("set.granted", 13, .semibold), wide("set.grant", 13, .medium) + 26) > 560 * s - 60 { check("set.ax \(lang) \(scale) \(legible)", false) }
            if wide("set.auto", 13) + 54 > 560 * s - 60 { check("set.auto \(lang) \(scale)", false) }
        } } }
        print(failed == 0 ? "Tout est bon." : "\(failed) échec(s).")
        return failed == 0 ? 0 : 1
    }
}

@MainActor
enum Capture {
    static func run(_ screen: String, _ theme: String, _ path: String) -> Int32 {
        _ = NSApplication.shared; NSApp.setActivationPolicy(.prohibited)
        let env = ProcessInfo.processInfo.environment, m = Model.shared
        m.preview = true
        var c = Config()
        c.theme = theme == "sand" ? .light : .dark; c.split = screen == "split"
        c.textScale = env["MHAZE_TEXT"].flatMap(Double.init) ?? 1; c.legibleFont = env["MHAZE_LEGIBLE"] != nil; c.language = env["MHAZE_LANG"] ?? "fr"
        m.config = c; m.editDark = true; m.atLogin = true; m.trusted = env["MHAZE_UNTRUSTED"] == nil
        m.showSettings = screen == "settings"
        Socle.brand(Brand.name, color: Brand.color); m.applyTheme(); Sizes.measure()
        let view: NSView
        switch screen {
        case "panel": view = NSHostingView(rootView: QuickPanel())
        case "hello": view = NSHostingView(rootView: HelloBubble { _ in })
        case "about": view = About.makeWindow().contentView!
        default: view = NSHostingView(rootView: RootView().frame(width: Sizes.base.width, height: Sizes.base.height))
        }
        if screen != "about" { view.frame = NSRect(origin: .zero, size: view.fittingSize) }
        let w = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
        w.appearance = NSAppearance(named: theme == "sand" ? .aqua : .darkAqua); w.contentView = view
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(view.bounds.width * 2), pixelsHigh: Int(view.bounds.height * 2), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return 1 }
        rep.size = view.bounds.size
        view.cacheDisplay(in: view.bounds, to: rep)
        do { try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path)) } catch { print(error); return 1 }
        print("\(screen) \(theme) \(Int(view.bounds.width)) × \(Int(view.bounds.height))")
        return 0
    }
}
