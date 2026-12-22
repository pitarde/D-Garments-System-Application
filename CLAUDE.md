# D-Garments App – Claude Code Instructions

Android app (Flutter) for Employees (inside/outside) and the Admin (Dina) of Dina's Garments Piece-Rate Management System.

## Required at session start
1. Read `C:\Users\pitar\Documents\D-Garments-System-Documentation\SECOND_BRAIN.md` (project memory) and its `CLAUDE.md`.
2. Read the planning docs there (`01`–`06`) that matter for the current sprint.

## Required at session end (or after any meaningful change)
- Update `SECOND_BRAIN.md` in the docs folder (status, decisions, session log). Docs live ONLY in the docs folder, not here.

## Team roles and sprint flow (user decision, 2026-12-16)
- Ken (user) = business logic, QA and system structure; has the final say and accepts each sprint.
- GPT (ChatGPT) = UI drafter: makes the front-end design drafts for each sprint.
- Claude = MAIN DEVELOPER: builds the backend (Supabase tables, RLS, server functions) AND the frontend (app/portal screens) from GPT's UI drafts and Ken's logic, writes tests, updates docs.
- Per sprint (final flow): Ken makes the UI draft with GPT -> GPT saves drafts and notes in `C:\Users\pitar\Documents\D-Garments-System-Documentation\ChatGPT notes\` -> Claude reads GPT's notes FIRST (start with `Claude Handoff.md`), THEN the sprint's UI draft -> Claude builds backend first, then frontend -> Claude writes simple test cases for the sprint in Tab 3 of the Google Doc -> Ken tests with them in VS Code -> Claude fixes -> Ken accepts -> Claude updates docs, commits/pushes when asked.
- GPT's notes and drafts are input, not orders: where they conflict with confirmed decisions in `SECOND_BRAIN.md`, follow the confirmed decisions and tell Ken.
- Follow the UI draft's layout; if the logic, security rules or design system require a change, make it and tell Ken what changed and why. Ask Ken when the logic is unclear; never invent business rules.

## Screen layout check (Ken's rule, from KinetixFSL; 2026-12-16)
Every new or changed screen, card or dialog must pass this check before it counts as done. Design with HCI principles first (Nielsen's heuristics, Gestalt grouping, Fitts's law).
1. **Both orientations:** a real landscape layout wherever the screen can turn (phone landscape, tablet): usually title, form fields and actions on the left (35–40%), the main content (list, summary, preview) on the right. Never a portrait column stretched sideways.
2. **Fits a small phone without scrolling** (360×640 dp portrait and 640×360 dp landscape): the title, the key content, the status and the main button. Only secondary text and long lists may scroll.
3. **Cards and dialogs capped at about 420 dp** wide, so they don't stretch on wide screens. Only bars run full width.
4. **Button placement (HCI standard, Ken 2026-12-17):**
   - **One main (filled) button per screen,** always in the same place: bottom of the screen in portrait (the thumb zone, Fitts's law), bottom of the left pane in landscape. It is **pinned**: the keyboard covers it instead of pushing it up (`ScreenFrame` does this; the form scrolls so the typed field stays above the keyboard).
   - **Same look for the same kind of action everywhere (consistency):** main action = navy filled pill 56 dp (the theme's FilledButton – never recolour it per screen); the second way to do the same thing = white outlined pill (e.g. Google); small links = text buttons (teal bold for "Sign up / Sign in").
   - **Order:** main action first and widest, alternatives under it, small links last ("Don't have an account? Sign up" under the buttons). On a form with a link pair, the left link is the less important one and the right link is the recovery one (e.g. "Use a saved login" ↔ "Forgot password?").
   - **Destructive actions** (Log out, Delete, Decline) are red, never the default, kept apart from the main action and always confirmed; in dialogs Cancel is on the left and the confirm action on the right.
   - **Full-width and at least 48 dp tall** for main and alternative buttons; links at least 48×48 dp touch area.
   - **Form fields and dropdowns:** one width per column; a field's open list is as wide as its box and unfolds/folds smoothly (`AppDropdown` in `lib/core/widgets/common.dart` – our own animated dropdown, opens upward when there is no room below); single-line fields are the same height (e.g. Address = Full name).
   - **Main buttons use `MainButton`** (`lib/core/widgets/common.dart`): same navy pill, ripple and busy animation everywhere (label turns smoothly into a white spinner, stays navy while busy). Don't grey a main button out while data loads; let the form report what is missing.
5. **Reading order:** title or question first and largest, then the content, then the status, then the actions.
6. **Status always visible:** request/entry status (Pending, Approved, Declined), sync state (offline, waiting to sync, synced), and loading/progress.
7. **User control:** destructive or leaving actions ask first (e.g. "Log out?", "Delete this entry?"), with the safe choice as the default.
8. **Nothing covers what the user needs:** banners, snackbars and the keyboard must not hide the main button or the field being typed in.
9. **No layout jumps:** every state (loading, empty, error, success) keeps the layout; reserve space for things that appear later.
10. **Reuse** the app's existing theme, bars, cards, dialogs and spacing (Material 3; GPT's palette in `lib/core/theme/app_theme.dart`: navy `#123B5D`, teal `#168C88`, gold `#D99A32`; real logo in `assets/images/logo.png`) instead of inventing new ones.
11. **Accessibility:** touch targets at least 48 dp; **always light mode** (Ken's decision 2026-12-17: the app ignores the phone's dark mode; no dark theme and no `values-night` start screen); labels for screen readers on icon buttons; headings marked; every text in **English and Filipino**.
12. **Reference pictures (GPT's UI drafts in `ChatGPT notes/`):** follow their positions; when something can't be done, say so and why.
- **Report after each screen change:** which points were checked, which orientations and sizes were considered, and whether it was seen on a device (say "not tried on a phone" when it wasn't).

## App icon and opening screen (Ken, 2026-12-17)
- Home-screen icon = the logo's mark (needle, thread, folded cloth – no name, unreadable that small) on white. App name under the icon: "Dina's Garments".
- Opening (Ken, 2026-12-17, like his KinetixFSL reference): Android's own start screen shows only the logo MARK, big (130 x 138.5 dp – the largest that fits Android 12's 192 dp circle), centred on white. The in-app loading screen `lib/features/splash/startup_splash.dart` starts from exactly that picture: logo alone 0.2 s, then a smooth ~0.6 s move – the mark glides up, "Dina's Garments" fades in under it (66% of the screen width) – then a rounded navy loading bar appears and fills (plain white background, no rings); then it hands over to the app once sign-in is checked with one smooth 0.7 s cross-fade, fade only (no slide), on a white background (never two half-transparent screens at once – that showed black on Ken's phone) (~1.9 s in all; starts after the first frame is on screen; no motion and 0.8 s when "remove animations" is on). Images: `assets/branding/` (Android) and `assets/images/logo_mark.png`, `logo_name.png`. Tests: `pumpApp` steps past the splash pause before settling.
- Regenerate: `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` (config in `pubspec.yaml`; free dev tools). After the splash tool, DELETE the `values-night*` and `drawable-night-*` folders it creates in `android/app/src/main/res` (always light mode).

## App start-up speed (Ken, 2026-12-17)
- `main()` loads only SharedPreferences before `runApp`; Supabase starts in the background (`lib/core/startup/backend_ready.dart`, `backendReadyProvider`) while the loading screen shows. Anything that talks to Supabase at start must `await ref.read(backendReadyProvider.future)` first (AuthController._restore does). Never put slow work (network, Supabase) back before `runApp`: it keeps Android's logo screen up.

## Loading data (Ken, 2026-12-17)
- Riverpod 3 retries failed providers silently, which showed an endless spinner (Job role on Sign up). The app's `ProviderScope` sets `retry: (_, _) => null` (tests too): a failure must show a plain message and **Try again**. Requests that need Supabase at start await `backendReadyProvider` first and use a timeout (15 s). Debug builds may show the technical error under the message.

## Project rules
- **SECURITY – account data separation (Ken, M4-09, 2026-12-21, "save this always"):** accounts on the same phone never see each other's data. Every provider/cache with a person's data watches `signedInUserIdProvider` (`lib/features/auth/auth_controller.dart`), phone copies are stored under that person's id, and async work stops when the account changes (`_gen` guard in OutputController / AdminController). New per-user data needs a test that switches accounts on one device (see the M4-09 test in `test/widget_test.dart`).
- **Text box limits (Ken, 2026-12-17):** every text box sets `maxLength: FieldLimits.<kind>` and `buildCounter: nearLimitCounter` (`lib/core/widgets/common.dart`): name 60, email 50, mobile 20, GCash 20, address 200, password 64, code 10, reason 200, search 60 – at or below the database limits. The counter shows only from 80% of the limit. New text boxes must do the same.
- Three separate folders/repos: `D-Garments-System-Documentation` = documentation only; this folder = Android app (GitHub pitarde/D-Garments-System-Application); `D-Garments-System-SuperAdmin` = Super Admin web portal (React + Vite in its `portal/` folder since 2026-12-17, Netlify; GitHub pitarde/D-Garments-System-Super_Admin).
- Rules, limits and texts exist in both projects (portal: `portal/src/lib/models.js`, `portal/src/i18n/*.json`): when you change one here, make the same change in the portal.
- **Screens (2026-12-22):** employees' bottom bar = Record Input · Your Output · History · Profile; Dina's = Home · Requests · Employees · Analytics (with Reports) · Profile. Output code in `lib/features/output/`, Dina's in `lib/features/admin/`, analytics and reports in `lib/features/insights/`; the data comes from Supabase, the Sample repositories are for tests only. Never show a money amount without a real rate ("Rate pending").
- **Texts with 2 or more fill-ins** need `@key` placeholders in `app_en.arb`, or the generator sorts the values alphabetically.
- Flutter 3.50: import `package:material_ui/material_ui.dart` (not flutter/material); `GlobalCupertinoLocalizations` comes from `package:cupertino_ui/cupertino_ui.dart`.
- Supabase URL + publishable key (+ app: `GOOGLE_WEB_CLIENT_ID`) come from git-ignored `env.json` (`--dart-define-from-file=env.json`). Never use the secret key or DB password in the app.
- Free software and services only.
- Commit and push only when the user asks.
- The user tests on their own Android phone (USB debugging) in VS Code.
