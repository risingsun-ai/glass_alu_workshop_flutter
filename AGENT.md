# AGENT.md — AI Coding Agent Development & Architecture Guide

This file defines strict architectural invariants, module boundaries, and engineering rules for `glass_alu_optimizer` Flutter Client app.

---

## 1. Established Project & Architecture Rules




1. **Responsive & Adaptive:**
    - This must be Responsive and adaptive, (Phone, Tablet narrow, Tablet landscape, Desktop/Web) layouts. Use reusable component for this.

2. **Screen State & Api Client Fetch state:**
   - App loading, success, error, and any informative state should and must, and use AppSnack.info/warning/error/critical which are color coded.
   - Use Bloc/cubit listner for state.

3. **Reusable & Generic Widgets/Component:**
   - As much as possible use reusable, generic widgets don't repeat/scatter code everywhere.

4. ** Design System & Theme:**
   - Never drift from established DESIGN.md system & its `lib/theme` system. Don't use raw colors, spaces, fonts, border, ...
   - `DESIGN.md`: "Obsidian Neon" dark design system (Geist/JetBrains Mono, glassmorphism) — source of truth for UI styling.
   - Look `DESIGNS/` for inspiratioin and to sync the look and feel.

5. **Bilingual Localization:**
   - The app supports 'English' `EN_us` and 'Amharic' `ET_am`.
   - Every implementation shoud use `lib/l10n/arb/app_en.arb` and `lib/l10n/arb/app_am.arb`. No direct raw text usage.
---


### 2. Commit & PR Hygiene Rules
- **Conventional Commits**: PR titles and commit messages must strictly follow Conventional Commits (e.g. `feat(scope): ...`, `fix(scope): ...`, `refactor(scope): ...`, `chore(scope): ...`).
- **Atomic Codegen Pairing**: Never commit model or API interface changes without their generated `.g.dart` / `.freezed.dart` files. Run `build_runner` and commit both together in the same commit.
- **Bilingual Localization**: User-facing UI strings must always be added to both `lib/l10n/arb/app_en.arb` and `lib/l10n/arb/app_am.arb`.
- **Pre-Push Verification**: Run `dart analyze .` and `flutter test` before pushing to `origin` or cutting a release tag.

## Commands

```sh
flutter run -d Windows   # 
flutter test --coverage --test-randomize-ordering-seed random         # root tests (also `make run_unit`)
dart analyze .                                                        # very_good_analysis + bloc_lint
dart run bloc_tools:bloc lint .                                       # bloc lints (CI runs this)
dart format .                                                         # `make format` wraps this
flutter gen-l10n                                                      # l10n.yaml: ARB -> lib/l10n/gen (regenerates on flutter run)
```

- **Codegen** (api_client models + retrofit interfaces): run `dart run build_runner build --delete-conflicting-outputs` **from `packages/api_client`** (`make freeze` / `make build-runner`). Committed `.g.dart`/`.freezed.dart` must be regenerated and committed with model changes.
- CI uses Very Good Workflows: PR titles must be **semantic** (e.g. `feat(api_client): ...`), spell-check scans all `*.md` (add new words to `.github/cspell.json`), coverage is enforced, `format`/`analyze`/`test` run on push+PR to `main`.
- `very_good test` (README) requires the `very_good_cli` global package; plain `flutter test` works without it.

---

## Conventions

- Strict `very_good_analysis` lints at root (`public_member_api_docs: false`); `lib/l10n/gen` and platform dirs are excluded from analysis.
- Localization: Only English (`lib/l10n/arb/app_en.arb`) and Amharic (`lib/l10n/arb/app_am.arb`) are supported. Any addition or modification of user-facing UI text strictly requires updating both `app_en.arb` and `app_am.arb`. Never hardcode user-facing strings; always keep `@key` descriptions in `app_en.arb` for all new strings.
- `make clean` deletes `pubspec.lock`; `make build-android-apk` builds obfuscated APK with split debug info into `dist/`.