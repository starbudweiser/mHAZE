// mHAZE — contrôles Flat Mat de la maquette : mêmes mesures, mêmes rayons.
import AppKit
import SwiftUI

typealias C = Socle.C
@MainActor func ui(_ size: CGFloat, _ weight: NSFont.Weight = .regular) -> Font { Font(Fonts.ns(size * Sizes.text, weight)) }

struct MatButton: ButtonStyle {
    var primary = false, wide = false
    func makeBody(configuration c: Configuration) -> some View { Styled(c: c, primary: primary, wide: wide) }
    private struct Styled: View {
        let c: Configuration, primary: Bool, wide: Bool
        @ObservedObject private var m = Model.shared    // la taille du texte change en direct
        @State private var hover = false
        init(c: Configuration, primary: Bool, wide: Bool) { self.c = c; self.primary = primary; self.wide = wide }
        var body: some View {
            c.label.font(ui(13, .medium)).lineLimit(1).padding(.horizontal, 13).frame(maxWidth: wide ? .infinity : nil, minHeight: 28)
                .foregroundStyle(primary ? Color.white : C.text)
                .background(primary ? (hover ? C.accentFillHover : C.accentFill) : c.isPressed ? C.controlPressed : hover ? C.controlHover : C.control, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .contentShape(Rectangle()).onHover { hover = $0 }
        }
    }
}

struct Switch: View {
    let label: String, on: Bool, action: () -> Void
    var body: some View {
        Button(action: action) {
            Capsule().fill(on ? C.success : C.control).overlay(Capsule().strokeBorder(C.border, lineWidth: on ? 0 : 1))
                .overlay(alignment: .leading) { Circle().fill(.white).frame(width: 18, height: 18).offset(x: on ? 18 : 2) }
                .frame(width: 38, height: 22).animation(.easeOut(duration: 0.18), value: on).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(label).accessibilityValue(on ? "1" : "0").accessibilityAddTraits(.isToggle)
    }
}

struct Seg<V: Hashable>: View {
    let items: [(V, String)], selected: V
    var height: CGFloat = 26, help: [V: String] = [:]
    let pick: (V) -> Void
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.0) { v, text in
                let on = v == selected
                Button { pick(v) } label: {
                    Text(text).font(ui(13, on ? .semibold : .regular)).lineLimit(1).padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: height).foregroundStyle(on ? C.textStrong : C.textMuted)
                        .background(on ? Self.fill : .clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous)).contentShape(Rectangle())
                }.buttonStyle(.plain).help(help[v] ?? "").accessibilityAddTraits(on ? .isSelected : [])
            }
        }.padding(3).background(C.bgSunken, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
    private static var fill: Color { Socle.dynamic(dark: (0.251, 0.251, 0.2745, 1), light: (0.9686, 0.9451, 0.8902, 1)) }
}

/// Curseur de 6 px, bouton rond de 18 px. Glisser, cliquer, ou ← → au clavier.
struct MatSlider: View {
    let label: String, value: Double, range: ClosedRange<Double>, step: Double, shown: String
    let set: (Double) -> Void
    @FocusState private var focused: Bool
    private func snap(_ v: Double) -> Double { min(range.upperBound, max(range.lowerBound, ((v / step).rounded() * step * 100).rounded() / 100)) }
    var body: some View {
        GeometryReader { g in
            let w = g.size.width - 18, part = (value - range.lowerBound) / (range.upperBound - range.lowerBound), x = 9 + w * part
            ZStack(alignment: .leading) {
                Capsule().fill(C.control).frame(height: 6)
                Capsule().fill(C.accent).frame(width: x, height: 6)
                Circle().fill(.white).overlay(Circle().strokeBorder(.black.opacity(0.25), lineWidth: 0.5)).shadow(color: .black.opacity(0.35), radius: 1.5, y: 1)
                    .overlay(Circle().strokeBorder(C.focusRing, lineWidth: 2).padding(-3).opacity(focused ? 1 : 0))
                    .frame(width: 18, height: 18).offset(x: x - 9)
            }.frame(maxHeight: .infinity).contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { d in set(snap(range.lowerBound + (d.location.x - 9) / w * (range.upperBound - range.lowerBound))) })
        }.frame(height: 18)
            .focusable(interactions: .activate).focused($focused).focusEffectDisabled()
            .onMoveCommand { d in if d == .left { set(snap(value - step)) } else if d == .right { set(snap(value + step)) } }
            .accessibilityElement().accessibilityLabel(label).accessibilityValue(shown)
            .accessibilityAdjustableAction { set(snap(value + ($0 == .increment ? step : -step) * 5)) }
    }
}

struct SliderRow: View {
    let label: String, value: Double, range: ClosedRange<Double>, step: Double, shown: String
    let set: (Double) -> Void
    var body: some View {
        VStack(spacing: 4) {
            HStack { Text(label).font(ui(13)); Spacer(); Text(shown).font(ui(13, .semibold)).monospacedDigit().foregroundStyle(C.textStrong) }.frame(minHeight: 28)
            MatSlider(label: label, value: value, range: range, step: step, shown: shown, set: set)
        }
    }
}

struct Card<Content: View>: View {
    var grow = false, h: CGFloat = 16, v: CGFloat = 14
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }.padding(.horizontal, h).padding(.vertical, v)
            .frame(maxWidth: .infinity, maxHeight: grow ? .infinity : nil, alignment: .topLeading)
            .background(C.surface, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(C.border, lineWidth: 0.5))
    }
}

/// Liste déroulante : menu du système, habillage de la maquette.
struct Pick: View {
    let label: String, items: [(String, String)], selected: String
    let pick: (String) -> Void
    var body: some View {
        Menu {
            ForEach(items, id: \.0) { id, text in Button { pick(id) } label: { if id == selected { Label(text, systemImage: "checkmark") } else { Text(text) } } }
        } label: {
            HStack(spacing: 10) {
                Text(items.first { $0.0 == selected }?.1 ?? "").font(ui(13)).foregroundStyle(C.text)
                Spacer(minLength: 0)
                Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold)).foregroundStyle(C.textMuted)
            }.padding(.horizontal, 10).frame(minWidth: 120, minHeight: 26).background(C.control, in: RoundedRectangle(cornerRadius: 8, style: .continuous)).contentShape(Rectangle())
        }.menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize().accessibilityLabel(label)
    }
}
