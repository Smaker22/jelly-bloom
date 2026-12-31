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
- [x] 5x5 board, merging, cascades, scoring, moves
- [x] Level select, 5 starter levels, completed and game over screens
- [ ] Playtest on iPhone

## Next
Phase 3 (visual polish) starts after Phase 2 is playtested.

## Decisions
- Flutter, with the `material_ui` package for Material widgets
- Art is drawn in code; no third-party artwork
- 3 or more Rainbow Jellies burst and clear (bonus points)
- No state-management or storage packages until needed

## Open questions
- Currency tests come with Phase 4, when coins can be spent.
- Purchase validation: without a server, on-device checks can be bypassed. Decide before Phase 5.
- Permanent app ID, and check that the name "Jelly Bloom" is free on Play and as a trademark.
