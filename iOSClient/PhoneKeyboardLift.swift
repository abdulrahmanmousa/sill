import CoreGraphics

/// The modifier keys kept above the software keyboard on a phone held upright, whatever the keyboard's
/// height (asked for by mail; docs/steps/2026-11-19-keys-above-keyboard.md). `PhonePortraitLayout` places
/// its rows for no keyboard at all: the standard arrangement's key row where Apple's own keyboard leaves it
/// clear on most iPhones, and Larger Picture's exactly `keyboardClearance` above `keyboardHeight(for:)`, a
/// table of Apple's keyboards as measured. Nothing read the keyboard that came up, so a taller one covered
/// the key row, and ctrl, opt, cmd and shift with it: a third-party keyboard with a bar of its own, an input
/// method's candidates (44 pt more), an iPhone SE's own 233 pt keyboard (by 24 pt), and on the iPhone Duo's
/// cover every keyboard over 236 pt. This places the rows from the keyboard's real top as UIKit reports it
/// (`glass`, in the stream screen's space; KeyboardFrameMonitor's frame), only while the person's own
/// keyboard is up (StreamScreen's `keyboardShown`: never the drawer's search field, never a hardware
/// keyboard's hold):
/// - **The key row is never under the keyboard.** While the keyboard would cover it (its foot closer to the
///   glass than `keyboardClearance`), row 1, the thumbnails' row and the key row lift together by just that
///   much (`lift`, in whole points), and the picture's frame keeps its shape in the room left above them
///   (`frame(video:)`, from the room's top, centred across). The viewport is the layout's `picture` still, so
///   the Mac resizes nothing, and the lift is at most the picture's height. A keyboard that leaves the key
///   row clear moves nothing.
/// - **Hide Thumbnails While Typing** (`switchKey`, off unless turned on): while a keyboard is up the
///   thumbnails' row, the strip and the Menus button at its end, is tucked away (`tucked`) and the key row
///   takes its place, 16 pt under row 1's buttons as Larger Picture has it, so more of the trackpad shows
///   above the keyboard; the lift then only if the keyboard still covers the key row. Larger Picture's
///   arrangement has no thumbnails' row, so the switch changes nothing there.
/// - **Bigger Trackpad While Typing** (`typingKey`; docs/steps/2027-01-01-typing-trackpad.md): while a keyboard is up
///   row 1, the thumbnails and the key row are all away (`cleared`) and the trackpad runs from under the picture
///   (`pad(video:)`): 245 pt of it above the keyboard on an iPhone 13, where the rows left 39. Two buttons stand in its
///   top corners: one puts the keyboard away, the other shows the key row just above the keyboard (`keysOut`), the
///   trackpad then ending over it. The picture keeps its frame unless the trackpad and the key row would not both have
///   room (`leastPad`), and never moves as the key row comes and goes.
/// While anything moved, the trackpad runs from `rowGap` under the key row to `bottom` off the screen's
/// foot (under the keyboard but for what shows above it). The drawer follows row 1 (the standard one hangs
/// from it, Larger Picture's stands above it) and the dim is everything but row 1. Settings takes the
/// keyboard down as it opens, so nothing of it moves. On the iPhone Duo's cover upright, where the rows under the
/// picture reach into the camera's column (`PhonePortraitLayout.column`), a lift that would take any of them up
/// beside what iOS keeps of that column places every row as without the column (`layout` is then the
/// arrangement's `narrowed`) until the keyboard goes. Pure (CoreGraphics only), so
/// `Tests/checks/phone-keyboard-lift` compiles it with PhonePortraitLayout.swift and checks it at every size
/// and keyboard height.
struct PhoneKeyboardLift: Equatable {
    /// The UserDefaults key of Hide Thumbnails While Typing, read by the stream screen (`@AppStorage`) and the
    /// Settings panel's This iPhone; never sent. `-Sill.hideThumbnailsWhileTyping 1` turns it on for one run.
    static let switchKey = "Sill.hideThumbnailsWhileTyping"
    /// New behaviour is off unless turned on (Noah, 2026-11-18).
    static let defaultOn = false
    /// Bigger Trackpad While Typing's, read and kept as the one above. On unless turned off (asked for so, 2027-01-01).
    static let typingKey = "Sill.typingTrackpad"
    static let typingDefaultOn = true
    /// The least of the trackpad between the picture and the key row while typing: its two buttons, `cornerInset` round them.
    static let leastPad = cornerButton + 2 * cornerInset
    /// The two buttons in the trackpad's top corners, and how far in they stand.
    static let cornerButton: CGFloat = 44
    static let cornerInset: CGFloat = 10

    /// The arrangement the rows are placed from: the one for no keyboard (the standard one, or Larger Picture's
    /// above its estimate), or, on the Duo's cover while a lift would take a row that reaches into the camera's
    /// column up beside what iOS keeps of it, that arrangement `narrowed`. Its widths are the rows' as drawn.
    let layout: PhonePortraitLayout
    /// The software keyboard's top in the stream screen as UIKit reports it; nil while the person's own
    /// keyboard is not up. A top at or under the stream screen's foot is no keyboard.
    let glass: CGFloat?
    /// Whether the thumbnails' row (the strip and the Menus button beside it) is tucked away: Hide Thumbnails
    /// While Typing on, a keyboard up, the standard arrangement.
    let tucked: Bool
    /// Whether the rows are away and the trackpad has their place: Bigger Trackpad While Typing on, a keyboard up.
    let cleared: Bool
    /// Whether the key row shows while `cleared`, just above the keyboard: its button was tapped.
    let keysOut: Bool
    /// How far row 1 and everything under it down to the key row moved up, in whole points: what the
    /// keyboard would otherwise cover of the key row and its clearance, at most the picture's height.
    let lift: CGFloat
    let row1: CGRect
    let buttons: [CGRect]
    let buttonsBesideMenus: [CGRect]
    let menus: CGRect
    /// The thumbnails' row where it is drawn: lifted with row 1, and hidden while `tucked`.
    let strip: CGRect
    let stripBesideMenus: CGRect
    let keys: CGRect
    let caps: [CGRect]
    let trackpad: CGRect
    let ruler: CGRect
    let rulerBesideMenus: CGRect
    let drawer: CGRect
    let dim: [CGRect]
    /// The room the picture's frame keeps to: the layout's picture (the viewport, unchanged) less the lift at
    /// its foot.
    let room: CGRect

    /// `glass`: the keyboard's top in the stream screen, nil for none; `tuck`: Hide Thumbnails While Typing; `clear`: Bigger
    /// Trackpad While Typing, with the key row shown (`keys`) or not.
    init(_ layout: PhonePortraitLayout, glass: CGFloat?, tuck: Bool, clear: Bool = false, keys: Bool = false) {
        self.init(placing: layout, glass: glass, tuck: tuck, clear: clear, keys: keys)
        // The Duo's cover: nothing lifted beside what iOS keeps of the camera's column.
        if !clearOfColumn { self.init(placing: layout.narrowed, glass: glass, tuck: tuck, clear: clear, keys: keys) }
    }

    /// Whether every row as placed stays out of what iOS keeps of the Duo's cover column (the strip only while it shows).
    var clearOfColumn: Bool {
        if cleared { return [keys, trackpad].allSatisfy(layout.clearOfColumn) }
        return (tucked ? [row1, keys, trackpad, drawer] : [row1, strip, menus, keys, trackpad, drawer]).allSatisfy(layout.clearOfColumn)
    }

    private init(placing layout: PhonePortraitLayout, glass: CGFloat?, tuck: Bool, clear: Bool, keys out: Bool) {
        typealias L = PhonePortraitLayout
        self.layout = layout
        self.glass = glass
        let height = layout.size.height
        // A keyboard over the stream screen: its top above the screen's foot.
        let top: CGFloat? = glass.flatMap { $0 < height ? $0 : nil }
        tucked = tuck && top != nil && !layout.largerPicture
        cleared = clear && top != nil
        keysOut = cleared && out
        // The key row's top before any lift: the thumbnails' place while they are tucked away; while typing on the cleared
        // screen, the highest it may stand, the least trackpad over it (shown or not, so the picture stays as it comes).
        let clearedTop = layout.picture.maxY + L.rowGap + Self.leastPad + L.rowGap
        let keysTop = cleared ? clearedTop : tucked ? layout.strip.minY : layout.keys.minY
        let needed = top.map { keysTop + L.capHeight + L.keyboardClearance - $0 } ?? 0
        let lifted = min(layout.picture.height, max(0, needed.rounded(.up)))
        lift = lifted
        let up = -lifted
        row1 = layout.row1.offsetBy(dx: 0, dy: up)
        buttons = layout.buttons.map { $0.offsetBy(dx: 0, dy: up) }
        buttonsBesideMenus = layout.buttonsBesideMenus.map { $0.offsetBy(dx: 0, dy: up) }
        menus = layout.menus.offsetBy(dx: 0, dy: up)
        strip = layout.strip.offsetBy(dx: 0, dy: up)
        stripBesideMenus = layout.stripBesideMenus.offsetBy(dx: 0, dy: up)
        ruler = layout.ruler.offsetBy(dx: 0, dy: up)
        rulerBesideMenus = layout.rulerBesideMenus.offsetBy(dx: 0, dy: up)
        // While typing on the cleared screen just above the keyboard, in whole points, wherever that is.
        let overGlass = (top ?? height).rounded(.down) - L.keyboardClearance - L.capHeight
        let keysY = cleared ? max(keysTop - lifted, overGlass) : keysTop - lifted
        keys = CGRect(x: layout.keys.minX, y: keysY, width: layout.keys.width, height: layout.keys.height)
        caps = layout.caps.map { CGRect(x: $0.minX, y: keysY, width: $0.width, height: $0.height) }
        // The trackpad as laid out while nothing moved; else from the key row down.
        let padTop = tucked || lifted > 0 ? keys.maxY + L.rowGap : layout.trackpad.minY
        let laidPad = CGRect(x: layout.trackpad.minX, y: padTop, width: layout.trackpad.width,
                             height: max(0, height - L.bottom - padTop))
        // Under the picture's room, down to the key row while it shows.
        let clearedPad = layout.picture.maxY - lifted + L.rowGap
        let clearedFoot = keysOut ? keysY - L.rowGap : height - L.bottom
        trackpad = cleared ? CGRect(x: laidPad.minX, y: clearedPad, width: laidPad.width, height: max(0, clearedFoot - clearedPad)) : laidPad
        if layout.largerPicture {
            drawer = CGRect(x: layout.drawer.minX, y: layout.drawer.minY, width: layout.drawer.width,
                            height: max(0, layout.drawer.height - lift))
        } else {
            drawer = CGRect(x: layout.drawer.minX, y: layout.drawer.minY - lift, width: layout.drawer.width,
                            height: layout.drawer.height + lift)
        }
        dim = L.dim(around: row1, size: layout.size, column: layout.column)
        room = CGRect(x: layout.picture.minX, y: layout.picture.minY, width: layout.picture.width,
                      height: layout.picture.height - lift)
    }

    /// The frame the video is drawn in for a picture of `video`'s shape: the layout's (`picture`, or with
    /// Larger Picture `pane(video:)`) while it fits the room; else as tall as the room, at its own shape,
    /// whole points, centred across, from the room's top.
    func frame(video: CGSize) -> CGRect {
        let laid = layout.largerPicture ? layout.pane(video: video) : layout.picture
        guard laid.height > room.height else { return laid }
        let wide = min(room.width, (laid.width * room.height / laid.height + 0.01).rounded(.down))
        return CGRect(x: room.minX + ((room.width - wide) / 2).rounded(.down), y: room.minY, width: wide, height: room.height)
    }

    /// The trackpad as drawn under a picture of `video`'s shape: while typing on the cleared screen from right under its frame,
    /// which with Larger Picture may end well above the room's foot; else `trackpad`.
    func pad(video: CGSize) -> CGRect {
        guard cleared else { return trackpad }
        let top = min(trackpad.minY, frame(video: video).maxY + PhonePortraitLayout.rowGap)
        return CGRect(x: trackpad.minX, y: top, width: trackpad.width, height: trackpad.maxY - top)
    }

    /// The two buttons on that trackpad: the key row's in its top leading corner, the keyboard's in the trailing one.
    static func keysButton(on pad: CGRect) -> CGRect {
        CGRect(x: pad.minX + cornerInset, y: pad.minY + cornerInset, width: cornerButton, height: cornerButton)
    }
    static func keyboardButton(on pad: CGRect) -> CGRect {
        CGRect(x: pad.maxX - cornerInset - cornerButton, y: pad.minY + cornerInset, width: cornerButton, height: cornerButton)
    }

    /// Whether anything is placed otherwise than the layout has it.
    var moved: Bool { tucked || lift > 0 }

    /// Whether Settings offers Hide Thumbnails While Typing: wherever a phone's arrangement is drawn
    /// (`DuoLayout.phoneArrangement`: every iPhone, and the iPhone Duo for its cover), not on an iPad, whose
    /// halves have no thumbnails' row under the picture.
    static func offered(phoneArrangement: Bool) -> Bool { phoneArrangement }

    /// The console's line for the gates (PortraitStreamScreen, DEBUG), each time the placement changes: `keys:
    /// no keyboard`, `keys: as laid out, the key row 56 pt above the keyboard at 511`, `keys: lifted 34 pt, the
    /// key row 10 pt above the keyboard at 414, the picture 304×190 in a room of 359×190`, or `keys: the
    /// thumbnails tucked away, the key row 339–383, 128 pt above the keyboard at 511, the trackpad from 393`.
    func line(video: CGSize) -> String {
        guard let top = glass, top < layout.size.height else { return "keys: no keyboard" }
        // Whole points as whole numbers, anything else to a tenth.
        func n(_ v: CGFloat) -> String { abs(v - v.rounded()) < 0.01 ? "\(Int(v.rounded()))" : "\(Double((v * 10).rounded()) / 10)" }
        if cleared {
            let pad = pad(video: video)
            return "keys: the rows away, \(n(min(top, pad.maxY) - pad.minY)) pt of the trackpad from \(n(pad.minY)) above the keyboard at \(n(top)), "
                + (keysOut ? "the key row \(n(keys.minY))–\(n(keys.maxY))" : "no key row") + (lift > 0 ? ", the picture's room \(n(lift)) pt shorter" : "")
        }
        let clear = top - keys.maxY
        let above = "\(n(abs(clear))) pt " + (clear >= 0 ? "above" : "under") + " the keyboard at \(n(top))"
        var parts: [String] = []
        if tucked { parts.append("the thumbnails tucked away") }
        if lift > 0 { parts.append("lifted \(n(lift)) pt") }
        if parts.isEmpty { parts.append("as laid out") }
        var line = "keys: " + parts.joined(separator: ", ")
        line += tucked ? ", the key row \(n(keys.minY))–\(n(keys.maxY)), \(above)" : ", the key row \(above)"
        if lift > 0 {
            let f = frame(video: video)
            line += ", the picture \(n(f.width))×\(n(f.height)) in a room of \(n(room.width))×\(n(room.height))"
        }
        if moved { line += ", the trackpad from \(n(trackpad.minY))" }
        return line
    }

    /// The words, in one place for the check.
    enum Copy {
        static var title: String { String(localized: "Hide Thumbnails While Typing") }
        static var typingTitle: String { String(localized: "Bigger Trackpad While Typing") }
        /// Under that switch: what goes, what the two buttons left do, and that the rest comes back.
        static var typingFootnote: String { String(localized: "Held upright, while the keyboard is up the trackpad takes the place of the buttons, the thumbnails and the keys. Two buttons stay on it: one puts the keyboard away, and ⌘ shows the keys until you have used a shortcut. Everything comes back with the keyboard put away.") }
        /// Under the switch: what it does and when, what goes with the thumbnails, and that they come back.
        static var footnote: String { String(localized: "Held upright, while the keyboard is up the window thumbnails and the Menus button beside them step aside, so the keys sit right under the buttons and more of the trackpad shows. Put the keyboard away to bring them back.") }
    }
}
