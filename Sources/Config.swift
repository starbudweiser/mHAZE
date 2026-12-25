// mHAZE — réglages enregistrés (JSON dans Application Support). Un champ absent ou inconnu garde sa valeur par défaut.
import AppKit

struct VeilStyle: Codable, Equatable {
    var intensity: Double = 45          // 0 à 100
    var duration: Double = 0.3          // 0 à 5 s
    var color: String = "#000000"
    var blur: Double = 0                // 0 à 100 ; 0 : aucun flou
    var alpha: Double { intensity / 100 }
    /// Rayon du flou à l'écran.
    var radius: Double { WindowBlur.available ? blur * 0.4 : 0 }
    var sharp: VeilStyle { var s = self; s.blur = 0; return s }

    init(intensity: Double = 45, duration: Double = 0.3, color: String = "#000000", blur: Double = 0) {
        self.intensity = intensity; self.duration = duration; self.color = color; self.blur = blur
    }
    /// Un réglage absent (fichier d'une version plus ancienne) garde sa valeur par défaut, sans perdre les autres.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self), d = VeilStyle()
        func get<T: Decodable>(_ k: CodingKeys, _ v: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? v }
        self.init(intensity: get(.intensity, d.intensity), duration: get(.duration, d.duration), color: get(.color, d.color), blur: get(.blur, d.blur))
    }
    func checked(_ d: VeilStyle) -> VeilStyle {
        VeilStyle(intensity: intensity.isFinite ? min(100, max(0, intensity)) : d.intensity,
                  duration: duration.isFinite ? min(5, max(0, duration)) : d.duration,
                  color: color.range(of: "^#[0-9a-fA-F]{6}$", options: .regularExpression) != nil ? color : d.color,
                  blur: blur.isFinite ? min(100, max(0, blur)) : d.blur)
    }
}
struct PausedApp: Codable, Equatable, Identifiable { var id: String; var name: String }
struct Shortcut: Codable, Equatable {
    var keyCode: UInt32 = 0             // 0 : position de la lettre H dans la disposition active
    var modifiers: UInt32 = 0x1900      // Carbon : ⌘ 0x100, ⇧ 0x200, ⌥ 0x800, ⌃ 0x1000
    var label = "⌃⌥⌘H"
}
enum ThemeChoice: String, Codable, CaseIterable { case light, dark, auto }

struct Config: Codable, Equatable {
    static let textScales = [1.0, 1.15, 1.3, 1.5]
    var enabled = true
    var split = false                   // un voile pour l'apparence claire, un pour la sombre
    var dark = VeilStyle()              // voile unique quand `split` est faux
    var light = VeilStyle(intensity: 25, duration: 0.3, color: "#5a5a60")
    var wholeApp = false
    var perScreen = true
    var edges = false                   // voiler aussi la barre des menus et le Dock
    var edgesBlurred = true             // les flouter autant que l'arrière-plan
    var pausedApps: [PausedApp] = Config.suggested
    var shortcut = Shortcut()
    var theme = ThemeChoice.auto
    var language = "auto"
    var legibleFont = false
    var textScale = 1.0
    var zoom = 1.0
    var autoUpdate = true
    var setupDone = false

    private enum Old: String, CodingKey { case edgesBlur }
    init() {}
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func get<T: Decodable>(_ k: CodingKeys, _ d: T) -> T { (try? c.decodeIfPresent(T.self, forKey: k)) ?? d }
        let d = Config()
        enabled = get(.enabled, d.enabled); split = get(.split, d.split); dark = get(.dark, d.dark); light = get(.light, d.light)
        wholeApp = get(.wholeApp, d.wholeApp); perScreen = get(.perScreen, d.perScreen); edges = get(.edges, d.edges); pausedApps = get(.pausedApps, d.pausedApps)
        shortcut = get(.shortcut, d.shortcut); theme = get(.theme, d.theme); language = get(.language, d.language)
        legibleFont = get(.legibleFont, d.legibleFont); textScale = get(.textScale, d.textScale); zoom = get(.zoom, d.zoom)
        autoUpdate = get(.autoUpdate, d.autoUpdate); setupDone = get(.setupDone, d.setupDone)
        // Fichier modifié à la main ou abîmé : les valeurs hors limites sont ramenées dans leur plage.
        dark = dark.checked(d.dark); light = light.checked(d.light)
        // Version 1.2.0 : un flou chiffré à part, `edgesBlur` ; 0 voulait dire « net ».
        let old = try? decoder.container(keyedBy: Old.self).decodeIfPresent(Double.self, forKey: .edgesBlur)
        edgesBlurred = get(.edgesBlurred, edges ? old != 0 : d.edgesBlurred)
        if !Config.textScales.contains(textScale) { textScale = 1 }
        if !zoom.isFinite || !(0.9...1.5).contains(zoom) { zoom = 1 }
    }

    /// Applis plein écran courantes, proposées seulement si elles sont installées.
    static var suggested: [PausedApp] {
        [PausedApp(id: "com.blackmagic-design.DaVinciResolve", name: "DaVinci Resolve"), PausedApp(id: "fr.stephan.mtheater", name: "mTHEATER")]
            .filter { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0.id) != nil }
    }

    static var folder: URL {
        if let forced = ProcessInfo.processInfo.environment["MHAZE_DATA"] { return URL(fileURLWithPath: forced) }
        let dev = (Bundle.main.bundleIdentifier ?? "").hasSuffix(".dev")
        return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(dev ? "mHAZE DEV" : "mHAZE")
    }
    static var file: URL { folder.appendingPathComponent("config.json") }
    static func load() -> Config {
        guard let data = try? Data(contentsOf: file) else { return Config() }
        if let c = try? JSONDecoder().decode(Config.self, from: data) { return c }
        // Fichier illisible : gardé à côté avant de repartir des valeurs par défaut.
        try? data.write(to: folder.appendingPathComponent("config-illisible.json"))
        return Config()
    }
    func save() {
        let e = JSONEncoder(); e.outputFormatting = [.prettyPrinted, .sortedKeys]
        do {
            try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            try e.encode(self).write(to: Self.file, options: .atomic)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: Self.file.path)
        } catch { NSLog("mHAZE : réglages non enregistrés : \(error.localizedDescription)") }
    }
}

extension NSColor {
    convenience init(hex: String) {
        let v = UInt32(hex.dropFirst(), radix: 16) ?? 0
        self.init(srgbRed: CGFloat(v >> 16 & 255) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1)
    }
}
