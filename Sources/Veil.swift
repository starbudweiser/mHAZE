// mHAZE — le voile : deux panneaux par écran, pour fondre de l'ancienne position vers la nouvelle.
import AppKit

/// Flou derrière une fenêtre : fonction privée de macOS, cherchée à l'exécution. Absente, l'option disparaît des réglages.
enum WindowBlur {
    private typealias Connection = @convention(c) () -> Int32
    private typealias SetRadius = @convention(c) (Int32, Int32, Int32) -> Int32
    private static let calls: (Connection, SetRadius)? = {
        guard let lib = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY),
              let c = dlsym(lib, "SLSMainConnectionID"), let s = dlsym(lib, "SLSSetWindowBackgroundBlurRadius") else { return nil }
        return (unsafeBitCast(c, to: Connection.self), unsafeBitCast(s, to: SetRadius.self))
    }()
    static var available: Bool { calls != nil }
    static func set(_ window: Int, _ radius: Int) { if let (c, s) = calls { _ = s(c(), Int32(window), Int32(radius)) } }
}

final class VeilPanel: NSPanel {
    /// Essais : le voile apparaît alors dans les captures d'écran.
    static let capturable = ProcessInfo.processInfo.environment["MHAZE_CAPTURABLE"] != nil
    init(frame: NSRect) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isFloatingPanel = false
        level = .normal
        hidesOnDeactivate = false
        ignoresMouseEvents = true
        hasShadow = false
        isOpaque = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        alphaValue = 0
        // Présent sur tous les bureaux, retiré par Mission Control, absent de ⌘` et du plein écran.
        collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle, .fullScreenNone]
        sharingType = Self.capturable ? .readOnly : .none
        setAccessibilityElement(false)
        backgroundColor = .clear
        contentView?.wantsLayer = true      // aplat dessiné par Core Animation, sans image à la taille de l'écran
    }
    var tint = "" {
        didSet { if tint != oldValue { quietly { contentView?.layer?.backgroundColor = NSColor(hex: tint).cgColor } } }
    }
    /// Bas du voile en dégradé, sur cette hauteur : le flou s'y éteint sans ligne de coupe.
    func feather(_ h: CGFloat) {
        guard let layer = contentView?.layer else { return }
        let size = frame.size
        quietly {
            guard h > 0, size.height > h else { layer.mask = nil; return }
            let g = (layer.mask as? CAGradientLayer) ?? CAGradientLayer()
            g.frame = CGRect(origin: .zero, size: size)
            g.startPoint = CGPoint(x: 0.5, y: 0); g.endPoint = CGPoint(x: 0.5, y: 1)
            g.colors = [NSColor.black.withAlphaComponent(0).cgColor, NSColor.black.cgColor]
            g.locations = [0, NSNumber(value: Double(h / size.height))]
            layer.mask = g
        }
    }
    private(set) var dim = 0.0, blur = 0.0
    private var radius = 0
    var isClear: Bool { dim < 0.004 && blur < 0.5 }

    /// Sans flou, l'assombrissement est l'opacité de la fenêtre. Avec flou, c'est celle de l'aplat : une fenêtre
    /// translucide mêlerait l'image nette à l'image floue.
    func show(dim: Double, blur: Double) {
        self.dim = dim; self.blur = blur
        let r = Int(blur.rounded())
        let layerOpacity = Float(r > 0 ? dim : 1)
        if contentView?.layer?.opacity != layerOpacity { quietly { contentView?.layer?.opacity = layerOpacity } }
        if r != radius { radius = r; WindowBlur.set(windowNumber, r) }
        alphaValue = r > 0 ? 1 : dim
    }
    private func quietly(_ change: () -> Void) { CATransaction.begin(); CATransaction.setDisableActions(true); change(); CATransaction.commit() }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ r: NSRect, to s: NSScreen?) -> NSRect { r }
}

@MainActor
final class ScreenVeil {
    private struct Look: Equatable { var dim = 0.0, blur = 0.0 }
    private var current: VeilPanel
    private var other: VeilPanel
    private(set) var placement = Placement.hidden
    private var link: CADisplayLink?
    private var started: CFTimeInterval = 0
    private var duration = 0.0
    private var from = Look(), goal = Look()    // voile du dessus
    private var totalFrom = Look()              // effet cumulé des deux voiles au départ
    var ids: Set<Int> { [current.windowNumber, other.windowNumber] }

    init(frame: NSRect) { current = VeilPanel(frame: frame); other = VeilPanel(frame: frame) }
    func move(_ frame: NSRect) { for p in [current, other] where p.frame != frame { p.setFrame(frame, display: true) } }
    func feather(_ h: CGFloat) { current.feather(h); other.feather(h) }
    func close() { stop(); current.orderOut(nil); other.orderOut(nil); placement = .hidden }

    /// `order` : fenêtres de l'avant vers l'arrière, voiles compris, pour ne ranger que si nécessaire. Absent : le niveau suffit.
    func apply(_ next: Placement, style: VeilStyle, order: [Int]?) {
        current.tint = style.color; other.tint = style.color
        let look = Look(dim: style.alpha, blur: style.radius)
        guard next != .hidden, look != Look() else { placement = .hidden; fade(to: Look(), style.duration); return }
        if next == placement || (placement == .hidden && current.isClear) {
            placement = next
            if !isPlaced(next, order) { put(current, next) }
            fade(to: look, style.duration)
            return
        }
        // Nouvelle cible : l'ancien voile s'efface pendant que le nouveau monte.
        if !other.isClear { let t = cumulated; current.show(dim: t.dim, blur: t.blur); other.show(dim: 0, blur: 0) }
        swap(&current, &other)
        placement = next
        put(current, next)
        fade(to: look, style.duration, restart: true)
    }

    /// Deux flous superposés se composent comme les côtés d'un triangle rectangle.
    private var cumulated: Look { Look(dim: 1 - (1 - current.dim) * (1 - other.dim), blur: hypot(current.blur, other.blur)) }
    private func put(_ p: VeilPanel, _ place: Placement) {
        switch place {
        case .below(let id): p.order(.below, relativeTo: id)
        case .top: p.orderFrontRegardless()
        case .level(let n): p.level = NSWindow.Level(n); p.orderFrontRegardless()
        case .hidden: break
        }
    }
    private func isPlaced(_ place: Placement, _ order: [Int]?) -> Bool {
        guard let order else { return current.isVisible }
        guard current.isVisible, let mine = order.firstIndex(of: current.windowNumber) else { return false }
        switch place {
        case .below(let id): return mine > 0 && order[mine - 1] == id
        case .top: return mine == 0 || order[..<mine].allSatisfy { NSApp.window(withWindowNumber: $0) is VeilPanel }
        case .hidden, .level: return true
        }
    }

    private func fade(to look: Look, _ seconds: Double, restart: Bool = false) {
        let now = Look(dim: current.dim, blur: current.blur)
        if !restart && goal == look && (link != nil || now == look) { return }
        goal = look; from = now; totalFrom = cumulated; duration = seconds
        if seconds <= 0 || (now == look && other.isClear) { step(1); return }
        started = CACurrentMediaTime()
        if link == nil, let screen = current.screen ?? NSScreen.main {
            link = screen.displayLink(target: self, selector: #selector(tick))
            link?.add(to: .main, forMode: .common)
        }
        if link == nil { step(1) }
    }
    @objc private func tick() { step(min(1, (CACurrentMediaTime() - started) / duration)) }

    /// L'effet cumulé des deux voiles va droit au but : le fond ne pompe pas pendant l'échange.
    private func step(_ t: Double) {
        let e = 1 - pow(1 - t, 2)
        func mix(_ a: Double, _ b: Double) -> Double { t >= 1 ? b : a + (b - a) * e }
        let dim = mix(from.dim, goal.dim), blur = mix(from.blur, goal.blur)
        current.show(dim: dim, blur: blur)
        if !other.isClear || other.isVisible {
            let total = mix(totalFrom.dim, goal.dim), totalBlur = mix(totalFrom.blur, goal.blur)
            if t >= 1 { other.show(dim: 0, blur: 0); other.orderOut(nil) }
            else { other.show(dim: dim >= 1 ? 0 : max(0, 1 - (1 - total) / (1 - dim)), blur: max(0, totalBlur * totalBlur - blur * blur).squareRoot()) }
        }
        guard t >= 1 else { return }
        stop()
        if goal == Look() { current.orderOut(nil) }
    }
    private func stop() { link?.invalidate(); link = nil }
}
