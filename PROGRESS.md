# Progress

## Phase 1: Foundation
- [x] Project structure, theme, palette
- [x] Coin amounts in one config file
- [x] Splash, Home, navigation (other screens are placeholders)
- [x] App code (lib/) passes `flutter analyze` (GitHub Actions)
- [x] Tests pass and the Android debug APK builds (GitHub Actions)
- [x] Web preview deployed: https://smaker22.github.io/jelly-bloom/
- [ ] Check the preview on iPhone (Android device test still outstanding)

## Phase 2: Core gameplay
- [x] 7x7 swap-and-merge board, gravity, cascades, scoring, moves
- [x] Level select, 5 starter levels, completed and game over screens
- [ ] Playtest on iPhone

## Phase 3: Visual polish (in progress)
- [x] Six jelly characters; swap, merge, fall and sparkle animations
- [x] Original sound effects (generated in code), haptics, mute button
- [ ] Playtest; polish the other screens

- Look changed from pastel to bright candy colours on deep purple (owner request)

- [x] Spoken cheers and pop-up words on matches

- [x] Blinking, happy jellies; squishy taps; shake, flash and bigger bursts

## Next
Phase 3 (visual polish) starts after Phase 2 is playtested.

## Decisions
- Flutter, with the `material_ui` package for Material widgets
- Art is drawn in code; no third-party artwork
- Swap-and-merge (match-3 style) replaced tap-to-place on 2027-01-01, at the owner's request
- Three matched Rainbow Jellies burst for bonus points
- Only the five lowest jellies fall from the top
- No state-management or storage packages until needed

## Open questions
- Currency tests come with Phase 4, when coins can be spent.
- Purchase validation: without a server, on-device checks can be bypassed. Decide before Phase 5.
- Permanent app ID, and check that the name "Jelly Bloom" is free on Play and as a trademark.
