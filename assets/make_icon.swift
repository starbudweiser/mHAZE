// Icône de mHAZE : carré arrondi en aplat bleu pâle, anneau et point. Ni ombre, ni contour, ni dégradé.
import AppKit
let out = CommandLine.arguments[1]
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSColor(srgbRed: 0.596, green: 0.847, blue: 0.890, alpha: 1).setFill()
NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186).fill()
// Même tracé que la barre des menus (grille de 18), agrandi : 29 px par unité.
let u: CGFloat = 29, o = 512 - 9 * u
NSColor(srgbRed: 0.086, green: 0.310, blue: 0.353, alpha: 1).set()
let ring = NSBezierPath(ovalIn: NSRect(x: o + 1.7 * u, y: o + 1.7 * u, width: 14.6 * u, height: 14.6 * u)); ring.lineWidth = 1.5 * u; ring.stroke()
NSBezierPath(ovalIn: NSRect(x: o + 4.1 * u, y: o + 4.1 * u, width: 5.8 * u, height: 5.8 * u)).fill()
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
