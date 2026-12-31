// mHAZE — fenêtre, réglages en feuille, panneau de l'icône et bulle d'accueil (maquettes/maquettes-detaillees.html).
import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct RootView: View {
    @ObservedObject var m = Model.shared
    var body: some View {
        VStack(spacing: 0) {
            band
            page.overlay { if m.showSettings { sheet } }
        }.foregroundStyle(C.text).font(ui(13)).background(C.bg).ignoresSafeArea(.container, edges: .top)
            .environment(\.locale, Locale(identifier: L.code))
    }

    private var band: some View {
        TitleBand(name: Brand.name).overlay(alignment: .trailing) {
            HStack(spacing: 10) {
                Text(L.t(m.config.enabled ? "state.on" : "state.off"))
                Switch(label: Brand.name, on: m.config.enabled) { m.config.enabled.toggle() }
                Button(L.t("settings")) { m.showSettings.toggle() }.buttonStyle(MatButton())
            }.padding(.trailing, 14)
        }
    }
    private var sheet: some View {
        ZStack(alignment: .top) {
            Socle.dynamic(dark: (0, 0, 0, 0.34), light: (0.169, 0.149, 0.098, 0.24)).onTapGesture { m.showSettings = false }
            SettingsSheet(m: m).frame(width: 560 * Sizes.text).padding(.top, 12)
        }
    }
    var page: some View { MainPage(m: m) }
}

struct MainPage: View {
    @ObservedObject var m: Model
    private let colors = [("#000000", "color.black"), ("#1b2a41", "color.night"), ("#3b2a1e", "color.brown"), ("#5a5a60", "color.gray"), ("#e9e2d2", "color.cream")]
    private var style: VeilStyle { m.config[keyPath: m.edited] }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text(L.t("main.title")).font(ui(18, .bold)).foregroundStyle(C.textStrong).frame(minHeight: 25)
                    Text(L.t("main.sub")).font(ui(12)).foregroundStyle(C.textMuted).frame(minHeight: 17)
                }
                Spacer()
                Button(L.t("main.reset")) { m.reset() }.buttonStyle(MatButton()).help(L.t("main.resetHelp"))
            }.padding(EdgeInsets(top: 12, leading: 16, bottom: 10, trailing: 16))
            HStack(alignment: .top, spacing: 10) {
                VStack(spacing: 10) { veil; more }.frame(maxWidth: .infinity)
                VStack(spacing: 10) { sharp; paused }.frame(maxWidth: .infinity)
            }.padding(.horizontal, 14).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 14)
        }
    }

    private func title(_ key: String) -> some View { Text(L.t(key)).font(ui(12, .semibold)).foregroundStyle(C.textStrong).frame(minHeight: 17) }

    private var veil: some View {
        Card {
            HStack {
                title("veil.title"); Spacer(minLength: 8)
                if m.config.split {
                    Seg(items: [(false, L.t("theme.light")), (true, L.t("theme.dark"))], selected: m.editDark) { m.editDark = $0 }.frame(width: 150 * Sizes.text).padding(.vertical, -6)
                }
            }.padding(.bottom, 6)
            SliderRow(label: L.t("veil.intensity"), value: style.intensity, range: 0...100, step: 1, shown: "\(Int(style.intensity)) %") { m.config[keyPath: m.edited].intensity = $0 }
            if WindowBlur.available {
                SliderRow(label: L.t("veil.blur"), value: style.blur, range: 0...100, step: 1, shown: style.blur == 0 ? L.t("veil.none") : "\(Int(style.blur)) %") { m.config[keyPath: m.edited].blur = $0 }.padding(.top, 4)
            }
            SliderRow(label: L.t("veil.duration"), value: style.duration, range: 0...5, step: 0.1, shown: style.duration == 0 ? L.t("veil.instant") : L.num(style.duration) + " s") { m.config[keyPath: m.edited].duration = $0 }
                .padding(.top, 4)
            Text(L.t("veil.color")).frame(minHeight: 18).padding(.top, 8)
            HStack(spacing: 8) {
                ForEach(colors, id: \.0) { hex, name in
                    Button { m.config[keyPath: m.edited].color = hex } label: {
                        RoundedRectangle(cornerRadius: 5, style: .continuous).fill(Color(nsColor: NSColor(hex: hex)))
                            .overlay(RoundedRectangle(cornerRadius: 5, style: .continuous).strokeBorder(.gray.opacity(0.5), lineWidth: 1)).padding(4)
                            .frame(width: 38, height: 30).background(style.color == hex ? C.surfaceSelected : .clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous)).contentShape(Rectangle())
                    }.buttonStyle(.plain).help(L.t(name)).accessibilityLabel(L.t(name)).accessibilityAddTraits(style.color == hex ? .isSelected : [])
                }
            }.padding(.top, 6)
        }
    }

    private var more: some View {
        Card(grow: true) {
            Spacer(minLength: 0)
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) { Text(L.t("split.title")); Text(L.t("split.sub")).font(ui(11.5)).foregroundStyle(C.textMuted) }.fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Switch(label: L.t("split.title"), on: m.config.split) { m.config.split.toggle() }
            }
            Spacer(minLength: 10)
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) { Text(L.t("edges.title")); Text(L.t("edges.sub")).font(ui(11.5)).foregroundStyle(C.textMuted) }.fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Switch(label: L.t("edges.title"), on: m.config.edges) { m.config.edges.toggle() }
            }
            if WindowBlur.available {
                HStack(spacing: 8) {
                    Text(L.t("edges.blur")).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Switch(label: L.t("edges.blur"), on: m.config.edgesBlurred) { m.config.edgesBlurred.toggle() }
                }.padding(.top, 10).disabled(!m.config.edges).compositingGroup().opacity(m.config.edges ? 1 : 0.4)
            }
            Spacer(minLength: 10)
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(L.t("shortcut"))
                    if m.shortcutFailed { Text(L.t("shortcut.taken")).font(ui(11.5)).foregroundStyle(C.warning) }
                }
                Spacer(minLength: 0)
                Button { m.recording.toggle() } label: {
                    Text(m.recording ? L.t("shortcut.type") : m.config.shortcut.label).font(ui(12, .semibold)).tracking(m.recording ? 0 : 1.4).foregroundStyle(C.textStrong)
                        .padding(.horizontal, 11).frame(minHeight: 26).background(m.recording ? C.surfaceSelected : C.control, in: RoundedRectangle(cornerRadius: 8, style: .continuous)).contentShape(Rectangle())
                }.buttonStyle(.plain).help(L.t("shortcut.help"))
            }
            Spacer(minLength: 0)
        }
    }

    private var sharp: some View {
        Card {
            title("sharp.title").padding(.bottom, 10)
            Text(L.t("sharp.windows")).frame(minHeight: 18)
            Seg(items: [(false, L.t("sharp.one")), (true, L.t("sharp.app"))], selected: m.config.wholeApp, help: [true: L.t("sharp.appHelp")]) { m.config.wholeApp = $0 }.padding(.top, 6)
            Text(L.t("sharp.screens")).frame(minHeight: 18).padding(.top, 14)
            Seg(items: [(true, L.t("sharp.each")), (false, L.t("sharp.only"))], selected: m.config.perScreen) { m.config.perScreen = $0 }.padding(.top, 6)
        }
    }

    private var paused: some View {
        Card(grow: true) {
            HStack { title("pause.title"); Spacer(minLength: 8); addMenu }.padding(.bottom, 10)
            let rows = VStack(spacing: 12) { ForEach(m.config.pausedApps) { PausedRow(m: m, app: $0) } }
            if m.config.pausedApps.isEmpty { Text(L.t("pause.none")).foregroundStyle(C.textMuted).frame(minHeight: 68, alignment: .topLeading) }
            else if m.config.pausedApps.count <= 2 { rows.frame(minHeight: 68, alignment: .top) }
            else { ScrollView { rows }.frame(height: 78 * Sizes.text) }
            Spacer(minLength: 10)
            Text(L.t("pause.hint")).font(ui(11.5)).foregroundStyle(C.textMuted).lineSpacing(1.5).fixedSize(horizontal: false, vertical: true)
        }
    }
    private var addMenu: some View {
        let running = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular && $0.bundleIdentifier != nil && $0.processIdentifier != getpid() && !m.isPaused($0.bundleIdentifier) }
            .sorted { ($0.localizedName ?? "").localizedCaseInsensitiveCompare($1.localizedName ?? "") == .orderedAscending }
        return Menu {
            ForEach(running, id: \.processIdentifier) { a in Button(a.localizedName ?? "?") { m.togglePause(id: a.bundleIdentifier!, name: a.localizedName ?? "?") } }
            Divider()
            Button(L.t("pause.other")) { choose() }
        } label: {
            Text(L.t("pause.add")).font(ui(13, .medium)).foregroundStyle(C.text).padding(.horizontal, 13).frame(minHeight: 28).background(C.control, in: RoundedRectangle(cornerRadius: 8, style: .continuous)).contentShape(Rectangle())
        }.menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
    }
    private func choose() {
        let p = NSOpenPanel()
        p.directoryURL = URL(fileURLWithPath: "/Applications"); p.allowedContentTypes = [.application]; p.prompt = L.t("pause.add")
        let done: (NSApplication.ModalResponse) -> Void = { r in
            guard r == .OK, let url = p.url, let id = Bundle(url: url)?.bundleIdentifier, !m.isPaused(id) else { return }
            m.togglePause(id: id, name: FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""))
        }
        if let w = AppDelegate.shared?.window { p.beginSheetModal(for: w, completionHandler: done) } else { p.begin(completionHandler: done) }
    }
}

private struct PausedRow: View {
    @ObservedObject var m: Model
    let app: PausedApp
    @State private var hover = false
    var body: some View {
        HStack(spacing: 8) {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.id) { Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable().frame(width: 24, height: 24) }
            else { Image(systemName: "app.dashed").frame(width: 24, height: 24).foregroundStyle(C.textMuted) }
            Text(app.name).lineLimit(1).truncationMode(.tail).help(app.name)
            Spacer(minLength: 0)
            Button { m.togglePause(id: app.id, name: app.name) } label: { Image(systemName: "xmark").font(.system(size: 10, weight: .semibold)).foregroundStyle(C.textMuted).frame(width: 24, height: 24).contentShape(Rectangle()) }
                .buttonStyle(.plain).opacity(hover ? 1 : 0).help(L.t("pause.remove", app.name)).accessibilityLabel(L.t("pause.remove", app.name))
        }.frame(minHeight: 28).contentShape(Rectangle()).onHover { hover = $0 }
    }
}

struct SettingsSheet: View {
    @ObservedObject var m: Model
    @ObservedObject var updates = UpdateEngine.shared
    private let names = ["fr": "Français", "en": "English", "es": "Español", "it": "Italiano"]
    private var version: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?" }

    var body: some View {
        VStack(spacing: 10) {
            HStack { Text(L.t("settings")).font(ui(17, .bold)).foregroundStyle(C.textStrong); Spacer(); Button(L.t("done")) { m.showSettings = false }.buttonStyle(MatButton()).keyboardShortcut(.cancelAction) }
            group {
                row(L.t("set.login")) { Switch(label: L.t("set.login"), on: m.atLogin) { m.setLogin(!m.atLogin) } }
                row(L.t("set.ax"), hint: L.t("set.axHint"), last: true) {
                    if m.trusted { Text(L.t("set.granted")).font(ui(13, .semibold)).foregroundStyle(C.success) } else { Button(L.t("set.grant")) { SystemAccess.request() }.buttonStyle(MatButton()) }
                }
            }
            group {
                row(L.t("set.theme")) { Seg(items: ThemeChoice.allCases.map { ($0, L.t("theme.\($0.rawValue)")) }, selected: m.config.theme, height: 22) { m.config.theme = $0 }.frame(width: 250 * Sizes.text) }
                row(L.t("set.language")) { Pick(label: L.t("set.language"), items: [("auto", L.t("set.langAuto"))] + L.codes.map { ($0, names[$0]!) }, selected: m.config.language) { m.config.language = $0 } }
                row(L.t("set.legible")) { Switch(label: L.t("set.legible"), on: m.config.legibleFont) { m.config.legibleFont.toggle() } }
                row(L.t("set.text")) { Seg(items: Sizes.texts.map { ($0, "\(Int(($0 * 100).rounded())) %") }, selected: m.config.textScale, height: 22) { m.config.textScale = $0 }.frame(width: 250 * Sizes.text) }
                row(L.t("set.zoom"), last: true) {
                    Pick(label: L.t("set.zoom"), items: InterfaceZoom.available(in: Sizes.area, base: Sizes.base).map { ("\($0)", InterfaceZoom.label($0)) }, selected: "\(m.shownZoom)") { m.config.zoom = Double($0) ?? 1 }
                }
            }
            group {
                row(L.t("set.auto")) { Switch(label: L.t("set.auto"), on: m.config.autoUpdate) { m.config.autoUpdate.toggle() } }
                row(L.t("set.version", version), last: true) { Button(L.t("set.check")) { updates.checkNow() }.buttonStyle(MatButton()).disabled(updates.isBusy).opacity(updates.isBusy ? 0.45 : 1) }
            }
        }.padding(.horizontal, 16).padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(C.bg).shadow(color: .black.opacity(0.22), radius: 16, y: 12))
            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(C.border, lineWidth: 0.5))
    }
    private func group<V: View>(@ViewBuilder _ rows: () -> V) -> some View { Card(h: 14, v: 0) { rows() } }
    private func row<V: View>(_ label: String, hint: String? = nil, last: Bool = false, @ViewBuilder _ control: () -> V) -> some View {
        HStack(spacing: 8) {
            Text(label)
            if let hint { Text(hint).font(ui(11.5)).foregroundStyle(C.textMuted) }
            Spacer(minLength: 8)
            control()
        }.lineLimit(1).frame(minHeight: 34).overlay(alignment: .bottom) { if !last { Rectangle().fill(C.border).frame(height: 1) } }
    }
}

// MARK: Sous l'icône

struct Floating<V: View>: View {
    var width: CGFloat
    @ViewBuilder let content: V
    var body: some View {
        content.padding(16).frame(width: width * Sizes.text).foregroundStyle(C.text).font(ui(13))
            .background(C.surfaceRaised, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(C.border, lineWidth: 0.5))
    }
}

struct QuickPanel: View {
    @ObservedObject var m = Model.shared
    var body: some View {
        let v = m.config[keyPath: m.active].intensity
        Floating(width: 252) {
            VStack(spacing: 0) {
                HStack { Text(L.t("main.title")).font(ui(13, .bold)); Spacer(); Switch(label: L.t("main.title"), on: m.config.enabled) { m.config.enabled.toggle() } }.frame(minHeight: 28)
                SliderRow(label: L.t("veil.intensity"), value: v, range: 0...100, step: 1, shown: "\(Int(v)) %") { m.config[keyPath: m.active].intensity = $0 }.padding(.top, 10)
                HStack(spacing: 8) {
                    Button(L.t("settings")) { Presence.shared.closePanel(); AppDelegate.shared?.showMain() }.buttonStyle(MatButton(wide: true))
                    Button(L.t("quit")) { NSApp.terminate(nil) }.buttonStyle(MatButton(wide: true))
                }.padding(.top, 14)
            }
        }
    }
}

struct HelloBubble: View {
    @State var login = true
    var arrow: CGFloat = 0      // abscisse de la pointe depuis le centre de la bulle
    let done: (Bool) -> Void
    var body: some View {
        Floating(width: 300) {
            VStack(alignment: .leading, spacing: 0) {
                Text(branded: L.t("hello.title")).font(ui(15, .bold)).foregroundStyle(C.textStrong)
                Text(L.t("hello.text")).foregroundStyle(C.textMuted).fixedSize(horizontal: false, vertical: true).padding(.top, 5).padding(.bottom, 12)
                HStack { Text(L.t("set.login")); Spacer(); Switch(label: L.t("set.login"), on: login) { login.toggle() } }.frame(minHeight: 28).padding(.bottom, 12)
                Button(L.t("hello.ok")) { done(login) }.buttonStyle(MatButton(primary: true, wide: true)).keyboardShortcut(.defaultAction)
            }
        }.padding(.top, 6).background(alignment: .top) { Rectangle().fill(C.surfaceRaised).frame(width: 12, height: 12).rotationEffect(.degrees(45)).offset(x: arrow, y: 1) }
    }
}
