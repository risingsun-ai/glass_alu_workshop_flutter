# Glass & Aluminum Workshop — Project Standards

Always follow and respect **all** project rules in `AGENT.md` and `DESIGN.md` whenever creating or updating any code in this repository:

1. **Bilingual Localization (English & Amharic — Zero Hardcoded Strings)**
   - Whenever you add or edit any Flutter widget, make sure it is multilingual (`English` & `Amharic`) and uses the localization files (`lib/l10n/arb/app_en.arb` and `lib/l10n/arb/app_am.arb`).
   - Never hardcode user-facing UI strings (`Text('...')`, `labelText:`, `hintText:`, `tooltip:`, modal titles/buttons, empty states).
   - Add every new key to **both** `app_en.arb` (with `@key` description) and `app_am.arb`, then run `flutter gen-l10n`.
   - Keep standard technical/CNC codes (`G54`, `G00`, `DXF`, `mm`, `ETB`) untranslated.
   - **Cubit/Bloc Feedback**: Never emit raw English `feedbackMessage` strings from Cubits/Blocs. Use `AppFeedback.*` tokens from `lib/core/app_feedback.dart`, which `AppSnack` resolves via `AppLocalizations`.

2. **Reusable & Generic Widgets/Components**
   - As much as possible, use reusable, generic widgets—do not repeat or scatter duplicate UI code everywhere.
   - Never use raw `showDialog` / `AlertDialog` or `ScaffoldMessenger.of(context).showSnackBar(...)`. Use `showObsidianModal` / `ObsidianModal` / `ObsidianConfirmModal.show` and `AppSnack.info/success/warning/error/critical`.

3. **State Management**
   - Use **Bloc/Cubit** state management (`flutter_bloc`), with `BlocListener` / `BlocConsumer` routing loading, success, warning, and error states through `AppSnack`.

4. **Design System & Theme (`lib/theme/`)**
   - Never drift from `DESIGN.md` and `lib/theme/`. Never use raw `Color(0x...)`, `Colors.*` (except `Colors.transparent` where required), or `.withOpacity(...)`—use `AppPalette.*` and `AppPalette.a(color, alpha)`.
   - Use `context.space.*`, `context.radii.*`, and `context.type.*` instead of magic numbers or raw `TextStyle`.

5. **Responsive & Adaptive**
   - Support Phone, Tablet Narrow, Tablet Landscape, and Desktop/Web layouts using `ResponsiveLayout` / `ResponsiveContextX`.

6. **Pre-Finish Verification**
   - After any UI, localization, or Cubit/Bloc change, run:
     - `flutter gen-l10n` (if ARB files changed)
     - `dart analyze lib test` (0 errors, 0 warnings)
     - `flutter test` (all tests passing)
