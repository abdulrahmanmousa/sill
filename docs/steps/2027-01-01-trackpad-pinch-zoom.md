**Trackpad mode: a pinch zooms the picture (2027-01-01).** In Trackpad mode the pad over the picture took both fingers
and a pinch did nothing. Now, under Pinch's Zoom Picture, two fingers that pinch on it zoom the picture about the point
between them (1× to 5×, `StreamZoom.Stroke`, as in Direct Touch), and nothing is sent to the Mac. Zoom on ‹Mac› is as it was.

- Two fingers that move together scroll the Mac at any zoom (`scrollsZoomed`): one finger is the pointer there, so they are
  the only scroll. What moves a zoomed picture is the pointer: Follow the Pointer is always on in Trackpad mode, its switch
  dimmed and its footnote saying so.
- As a pinch ends, a pointer left out of view comes to the nearest place in it (`shownPointer`), so a tap never clicks where
  nothing shows.
- A second finger that joins a moving first no longer makes a scroll at once: the two pinch or scroll by how they go on
  (`secondJoined`).
- The on-screen trackpad beside the picture still scrolls with two fingers, as before.
- **Corrected after**: a pointer exactly on the frame's edge was a hair out of view at some zooms, and `shownPointer` then moved it 44 pt in. The
  check had not seen it: `CGPoint(x: .random(in: 0...1), …)` is the whole-number initializer, so its 20,000 pointers were all corners. Its
  places are now anywhere in the frame, one in four a corner. Mutants P1-P6 of pinch-routing and
  F3-F6 and S1 of stream-zoom had stopped applying with this branch; they do again.

Verified: stream-zoom, pinch-routing, pointer-presence, text-field-keyboard, harness-lists, localization and the other checks
the change touches; the touch rig's `RIG_ONLY=padzoom` strokes read by hand, and `RIG_ONLY=pad` 55 of 55. Untested: on a real
iPhone or iPad. The translations of the changed footnote are not a native speaker's.
