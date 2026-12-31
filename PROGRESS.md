# Progress

## Phase 1: Foundation
- [x] Project structure, theme, palette
- [x] Coin amounts in one config file
- [x] Splash, Home, navigation (other screens are placeholders)
- [x] App code (lib/) passes `dart analyze` with no issues (Dart 3.14.5, Flutter 3.47.0)
- [ ] Tests run (written in test/, not yet run)
- [ ] Android build and launch on a device

## Next
Phase 2 starts only after Phase 1 runs on a real device or emulator.

## Decisions
- Flutter, with the `material_ui` package for Material widgets
- Art is drawn in code; no third-party artwork
- No state-management or storage packages until needed

## Open questions
- What do 3 Rainbow Jellies (the top level) do? Decide in Phase 2.
- Purchase validation: without a server, on-device checks can be bypassed. Decide before Phase 5.
- Permanent app ID, and check that the name "Jelly Bloom" is free on Play and as a trademark.
