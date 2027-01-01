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

Verified: stream-zoom, pinch-routing, pointer-presence, text-field-keyboard, harness-lists, localization and the other checks
the change touches; the touch rig's `RIG_ONLY=padzoom` strokes read by hand, and `RIG_ONLY=pad` 55 of 55. Untested: on a real
iPhone or iPad. The translations of the changed footnote are not a native speaker's.
