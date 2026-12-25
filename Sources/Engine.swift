// mHAZE — décision : où poser le voile sur chaque écran. Logique pure, vérifiée par `--selftest`.
import CoreGraphics

struct Win: Equatable { var id: Int; var pid: Int32; var frame: CGRect }
struct Display: Equatable { var id: UInt32; var frame: CGRect }

enum Placement: Equatable {
    case hidden
    case below(Int)     // juste sous cette fenêtre
    case top            // par-dessus toutes les fenêtres de l'écran
    case level(Int)     // bandes de la barre des menus et du Dock : niveau de macOS
}

enum Engine {
    struct Input {
        var windows: [Win]          // de l'avant vers l'arrière, sans les voiles
        var displays: [Display]
        var front: Int32            // appli au premier plan
        var frontIsFinder: Bool
        var desktop = false         // clic sur le bureau, même si le Finder a des fenêtres ouvertes
        var paused: Bool
        var wholeApp: Bool
        var perScreen: Bool
    }

    static func display(of w: CGRect, in displays: [Display]) -> UInt32? {
        displays.map { ($0.id, area($0.frame.intersection(w))) }.filter { $0.1 > 0 }.max { $0.1 < $1.1 }?.0
    }
    private static func area(_ r: CGRect) -> CGFloat { r.isNull ? 0 : r.width * r.height }

    /// Le point touche-t-il le bureau ? `area` : zone utile des écrans, sans barre des menus ni Dock.
    static func hitsDesktop(_ p: CGPoint, windows: [Win], area: [CGRect]) -> Bool {
        area.contains { $0.contains(p) } && !windows.contains { $0.frame.contains(p) }
    }

    static func plan(_ i: Input) -> [UInt32: Placement] {
        var out = Dictionary(uniqueKeysWithValues: i.displays.map { ($0.id, Placement.hidden) })
        // Finder actif sans fenêtre devant : macOS lui a donné la main pour le bureau.
        if i.paused || (i.frontIsFinder && (i.desktop || i.windows.first?.pid != i.front)) { return out }
        // Une appli sans fenêtre : la fenêtre du dessus reste nette.
        guard let target = i.windows.first(where: { $0.pid == i.front }) ?? i.windows.first,
              let home = display(of: target.frame, in: i.displays) else { return out }
        for d in i.displays {
            let here = i.windows.filter { display(of: $0.frame, in: i.displays) == d.id }
            if d.id == home {
                // Plein écran : la fenêtre couvre tout, barre des menus comprise.
                if target.frame.contains(d.frame.insetBy(dx: 1, dy: 1)) { continue }
                out[d.id] = .below(last(from: target, in: here, wholeApp: i.wholeApp).id)
            } else if spills(target.frame, on: d.frame) {
                out[d.id] = .below(target.id)       // fenêtre active à cheval sur deux écrans
            } else if let first = here.first {
                if first.frame.contains(d.frame.insetBy(dx: 1, dy: 1)) { continue }
                if i.perScreen || (i.wholeApp && first.pid == target.pid) { out[d.id] = .below(last(from: first, in: here, wholeApp: i.wholeApp).id) } else { out[d.id] = .top }
            } else if !i.perScreen { out[d.id] = .top }
        }
        return out
    }

    /// Fenêtres que la marge du flou ne doit pas couper : les nettes, devant le voile, ou `all` quand le fond est moins flou que les bandes.
    static func sharp(_ plan: [UInt32: Placement], _ windows: [Win], all: Bool = false) -> [UInt32: [CGRect]] {
        plan.compactMapValues { p in
            if all, p != .hidden { return windows.map(\.frame) }
            guard case .below(let id) = p, let i = windows.firstIndex(where: { $0.id == id }) else { return nil }
            return windows[...i].map(\.frame)
        }
    }

    private static func spills(_ w: CGRect, on d: CGRect) -> Bool {
        let r = w.intersection(d)
        return !r.isNull && r.width > 20 && r.height > 20
    }

    /// Dernière fenêtre nette : les fenêtres de la même appli qui suivent sans interruption (« Toute l'appli »),
    /// ou la fenêtre qui porte une feuille (centrée sur elle et contenue dedans).
    private static func last(from first: Win, in here: [Win], wholeApp: Bool) -> Win {
        guard let start = here.firstIndex(of: first) else { return first }
        var result = first
        for w in here[(start + 1)...] {
            guard w.pid == first.pid else { break }
            let sheet = abs(w.frame.midX - result.frame.midX) <= 2 && w.frame.insetBy(dx: -2, dy: -2).contains(result.frame) && w.frame != result.frame
            guard wholeApp || sheet else { break }
            result = w
        }
        return result
    }
}
