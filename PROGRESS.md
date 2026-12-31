# Progress

## Phase 1: Foundation
- [x] Project structure, theme, palette
- [x] Coin amounts in one config file
- [x] Splash, Home, navigation (other screens are placeholders)
- [x] App code (lib/) passes `flutter analyze` (GitHub Actions)
- [x] Tests pass and the Android debug APK builds (GitHub Actions)
- [x] Web preview deployed: https://smaker22.github.io/jelly-bloom/
- [ ] Check the preview on iPhone (Android device test still outstanding)

## Next
Phase 2 starts once Home and navigation are confirmed in the preview.

## Decisions
- Flutter, with the `material_ui` package for Material widgets
- Art is drawn in code; no third-party artwork
- No state-management or storage packages until needed

## Open questions
- What do 3 Rainbow Jellies (the top level) do? Decide in Phase 2.
- Purchase validation: without a server, on-device checks can be bypassed. Decide before Phase 5.
- Permanent app ID, and check that the name "Jelly Bloom" is free on Play and as a trademark.
