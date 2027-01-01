**A pinch on the on-screen trackpad can zoom the picture too (2027-01-01, on top of `trackpad-pinch-zoom`).**

Asked for by the person who uses Trackpad mode's pinch over the picture: the same zoom from the trackpad beside it.

- **Pinch on the Trackpad Too** (`Sill.pinchOnTrackpad`, Settings › Touch and Trackpad, under Pinch while that is Zoom Picture; off unless turned
  on). Two fingers that pinch on the trackpad beside the picture zoom it about the pointer, as a Mac's own trackpad does: where the fingers are on
  the pad says nothing of the picture (`StreamZoom.Stroke.moved(about:)`). Two that move together still scroll, at any zoom. The picture then
  follows the pointer whatever Follow the Pointer says, whose switch dims and says why. Nothing is sent to the Mac.
- The corrections under it, a commit of their own, are in the notes of `trackpad-pinch-zoom`.

Verified: pinch-routing (40 of 40 mutants), stream-zoom (74 of 74), pointer-presence and the settings and localization checks. The touch rig's
`RIG_ONLY=padpinch` strokes, read by hand: off, every stroke as before; on, a pinch zooms and sends nothing, two fingers together scroll.
Installed on an iPhone 13 for the person who asked for it. Untested: the iPhone Duo. The new translations are not a native speaker's.
