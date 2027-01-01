**An iPhone held upright: the trackpad takes the rows' place while the keyboard is up (2027-01-01).**

Asked for on an iPhone 13: with the keyboard up, row 1, the thumbnails and the key row leave 39 pt of the trackpad above it (111 with Hide
Thumbnails While Typing, none with Larger Picture). Of the options drawn up, the one chosen takes every row away.

- **Bigger Trackpad While Typing** (`Sill.typingTrackpad`, Settings › Bar and Keys; on unless turned off, as asked: a pull request would have it
  off). While a keyboard is up the trackpad starts 10 pt under the picture's own frame (`PhoneKeyboardLift.cleared`, `pad(video:)`): 245 pt of it on
  an iPhone 13. Two 44 pt buttons stay in its top corners. One puts the keyboard away. ⌘ brings the key row out 10 pt above the keyboard and takes
  it back; it also goes by itself once its modifiers are used, unless one is locked.
- The picture does not move as the key row comes and goes. Only a keyboard so tall that the buttons and the key row would not fit makes its frame
  smaller, by what is missing.
- Not while the app drawer, the tour or the touch controller is up. With the switch on, Hide Thumbnails While Typing has nothing to hide: its row
  is not in Settings, in search or in Favorites.

Verified: phone-keyboard-lift (1,431 checks, 70 of 70 mutants) and the settings, tour, portrait, full-screen, key-strokes, harness-lists and
localization checks. In the app on an iPhone 18 Pro simulator with Apple's keyboard: ⌘ brings the key row out, cmd then C puts it away, the other
button puts the keyboard away and every row comes back. Installed on an iPhone 13 for the person who asked for it. Untested: the iPhone Duo,
VoiceOver. The new translations are not a native speaker's.
