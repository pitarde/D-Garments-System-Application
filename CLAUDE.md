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
- **No manual test cases (Ken, 2026-12-23):** skip the "writes simple test cases in Tab 3" step above until Ken asks for them again. Automated tests in the code are still written and run.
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
6. **Status always visible:** request/entry status (Pending, Approved, Declined), sync state (only "You're offline"; Ken, 2026-12-22: never show employees how many changes wait to be sent), and loading/progress.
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

## Redesigned sign-in screens (Ken + GPT drafts, 2026-12-22)
- Log in, Sign up and Reset password use `AuthFrame` (`lib/core/widgets/auth_frame.dart`): cream header with logo and fabric (`brand_art.dart`, drawn in code), rounded panel, white 12 dp boxes with icons, and a navy 52 dp main button with 12 dp corners. These four screens (with the welcome screen) are the exception to the 56 dp pill of point 4; the other screens keep the pill until they are redesigned.
- The actions sit right under the form; when the form is longer than the screen they are pinned to the bottom. The keyboard never pushes them up.
- Get started (`lib/features/splash/first_launch_screen.dart`) shows whenever nobody is logged in: every opening while logged out and after every Log out (Ken, 2026-12-23; before: fresh installs only). `startStepProvider` in `auth_controller.dart` decides; a failed login stays on the login screen. Tapping it: the logo lifts away while Log in rises (0.6 s).
- Switching tabs in the bottom bar pops the page in (94% to 100% + fade, 0.26 s; `TabPopIn`, inside `ScreenFrame`); the top bar and tabs stay still. Every animation is skipped with "Remove animations".

## Redesigned Record Input (GPT draft, 2026-12-22)
- **One table design (Ken, 2026-12-24):** navy heading with white text (`tableTitleStyle`, 15, bigger than the rows), bold, left-aligned: `_OutputRow` (today's output) and `EarningsTable` (a day in Your Output, History and Notifications, Dina's request and paid days with the ⋯ menu through `menuOf`, and her Employee page). Number columns are capped so the operation keeps its room; list pop-ups are up to 384 dp wide.
- **Every Total is sky blue like the Recording today card (Ken, 2026-12-24; first mint):** `Brand.softBlue`, through `TotalBox` (Time out sheet, a payment in History, Request total) or the Total row of `EarningsTable`; also the day total above Dina's table. New totals of a list must do the same.
- The days under "Days included" in a History payment are mint green (`Brand.mint`, Ken, 2026-12-24); the Total under them stays sky blue.
- **Page titles are 18 dp, the size of "Hello, ..." (Ken, 2026-12-24; before 33),** their subtitle 14 (`ScreenFrame(redesigned: true)`).
- **Recording blinks everywhere (Ken, 2026-12-24):** a red `BlinkingDot` left of "Recording" for employees and Dina: `DayStatusBadge`, `StatusBadge(blinking: true)` on the Employees list, Today on an employee's page, and the Recording count on Home (only when someone records). All dots follow one beat. It uses a timer with short fades, not an endless animation, so `pumpAndSettle` still works in tests. Other statuses keep no dot.
- **Today's output is a table (Ken, 2026-12-24):** Style | Operation | Pieces and a pencil for Edit (`_OutputRow`, heading and rows share the column widths). Heading navy like the bottom bar with white text, all text bold, every column left-aligned. The Time out sheet keeps the list (`EntryTile`).
- `record_input_screen.dart` + `core/widgets/popups.dart` (pop-up / bottom sheet, motion, 12 dp buttons and boxes: `redesignTheme`, `showRedesignPopup`, `RiseIn`) + `entry_form.dart` (Add/Edit output: ONE pop-up, the style and operation lists slide inside it; Dina's Edit line / Add missing line use it too) + `core/widgets/brand_bar.dart`. `ScreenFrame(redesigned: true)` = floating actions (title size: see below). Reuse these for the next redesigned screens.
- **Time in and Time out are ONE button in the day card (Ken, 2026-12-26):** `_DayButton`; Time in turns into Time out in exactly the same place (0.4 s, no taps meanwhile). The card keeps room for the taller of its two texts, so the button never moves. Add output stays at the bottom right and appears after Time in. Exception to "main button at the bottom".
- Navy Time in, Add output and Time out are all filled here (the draft): exception to "one filled button per screen".
- Add/Edit output closes only with X, Cancel or Back (a stray tap must not lose typed work); the Time out sheets also go down when tapped outside. In a list, Back returns to the form.
- The Time out sheet grows with its outputs up to about five, then they scroll (Ken, 2026-12-24; before: one fixed size); the Style and Operation lists have no search box, are numbered and scroll with a scroll bar.
- **Statuses:** always `StatusBadge` / `DayStatusBadge` (Ken's picture, 2026-12-23: very light fill, thin line, dark text, faint shadow, no dot): peach = waiting, mint = paid/approved, lime = recorded, red = recording/declined, blue = information.
- Employees' tabs: Input, Output, History, Profile. The same navy bar as Dina's (Ken, 2026-12-23; `_TabBarStyle` in `home_shell.dart`): white icon, light teal label, no shape behind the tab.
- Filipino plurals: always write `{count}` in the `=1{}` part too; Filipino uses that form for 2, 3, 5, 12 ... ("1 piraso" showed for 12).

## Redesigned Your Output (GPT draft, 2026-12-23)
- `your_output_screen.dart`, `day_widgets.dart` (day rows and the day details pop-up, also used by History and Dina's Employee page) and `request_payment.dart`. Compact Request payment button at the right (`compactActionStyle`; the round buttons are gone), off when nothing can be requested; the week card says why.
- **A request needs output (Ken, 2026-12-26):** at least one waiting day has a recorded line (`OutputState.hasOutputToRequest`; the database refuses it too). Days without output go along, so Dina sees them with their reason. It counts output, not pesos: work without a price can be requested.
- `OutputController.requestPayment()` returns null when sent, else the error, which the pop-up shows so the person can try again. The page holds its old data while the pop-up is open (`_held`), so the days change after it closes.
- "Awaiting" (`short: true`) on Your Output, day rows and details; "Awaiting Dina" elsewhere.
- Pop-ups without anything typed (`dismissible: true`) also close with a tap outside.

## Redesigned History and Notifications (GPT drafts, 2026-12-23)
- `history_screen.dart` and `notices_page.dart`. `DayDrillPopup` (`day_widgets.dart`) = a summary whose days open inside the same pop-up (slide in, "Go back" / phone's Back slides back, X closes everything). History's pop-up only fades (`fadeOnly`).
- History shows only payments of the last 10 days (`paidHistoryDays`, `OutputState.recentlyPaid`; Ken, 2026-12-23): the payment records themselves are NEVER deleted (Dina, portal, reports). No "See all" there.
- Notifications: long press = select (check boxes, Cancel, Select all, Delete at the bottom); `delete_my_notices` only hides them from the employee (`output_changes.deleted_at`), the audit trail keeps the change.
- A recorded line carries its own price (`OutputEntry.price`, the price on its work date). Always use `catalog.rateOf(entry)` for recorded lines, never `rateFor`, or old days would show today's price.

## Redesigned Profile (GPT draft, 2026-12-23)
- `profile_screen.dart` (employees and Dina; hers has no bell, payment method or GCash number). Mobile, address, payment, GCash number and language are one draft: Save changes is on only while something differs, and the app's language changes only after saving. A newer profile from the server never overwrites changes not saved yet.
- Change password is a pop-up (`change_password_popup.dart`); `ChangePasswordScreen` is only the forced "Make your own password" after the first sign-in, which is with Google (Ken, 2026-12-24): it asks no old password (`AuthController.makeOwnPassword`, works only while `mustChangePassword`). `confirmAction` (Log out, Delete entry) uses the new pop-up with a red button.

## Redesigned admin Home (GPT draft, 2026-12-23)
- `admin_home_screen.dart`; `HomeWarnings` counts the warnings (only requests waiting to be paid; a request without prices counts once, no-output days with a reason one by one). Warnings are text only.
- Dina's bottom bar is navy with 4 tabs: Home, Requests, Employees, Analytics. Her Profile opens from the round button at the top right of the first three as a full page (`AdminProfilePage`, `openFullPage`, `CloseBar`): only an X, no logo, no bottom bar, like the employees' Notifications (Ken).

## Redesigned admin Requests (GPT draft, 2026-12-23)
- `requests_screen.dart` (Awaiting | Paid = `ChoiceSwitch`), `request_review_screen.dart` (opens with `openFullPage`: slides to the left, no fade – Ken), `admin_day_popup.dart` (one pop-up: the day, the Edit/Add form and the Delete question pop up in its place, no slide – Ken, `popInAgain`; the ⋯ menu has Edit, Delete, Add missing) and `mark_paid_popup.dart` (stays open when it fails; after paying, the Paid list shows).
- `EntryForm` works alone (`showEntryForm`) or as a view inside another pop-up (`onSave`, `onCancel`).
- Dina may still correct PAID output (Ken, 2026-12-19), although the draft shows Paid as read-only.
- Dina's paid lists (Requests > Paid, an employee's Paid history) also show only the last 10 days (Ken, 2026-12-23): `AdminState.recentlyPaid`, same rule as History (`inPaidHistory`). The records are never deleted.

## Redesigned admin Employees (GPT draft, 2026-12-23)
- `employees_screen.dart`: search + `ChoiceSwitch` (All | Inside | Outside) + `SortMenu` (job role) work together, result count, Clear filters. Details open with `openFullPage`.
- **Filter style (Ken, 2026-12-23):** `ChoiceSwitch` = white bar, the chosen one navy with white text. Use it for every filter or choice of 2-3 options. `SortMenu` = the compact Sort by menu (Your Output, Employees).

## Redesigned admin Analytics and Reports (GPT draft, 2026-12-23)
- `lib/features/insights/`: `analytics_screen.dart`, `reports_screen.dart` (`BrandBar(back: true)`, opens with `openFullPage` and the period of Analytics), `style_popup.dart` (`StyleCard` and its pop-up), `output_chart.dart`, `insight_widgets.dart` (`PeriodPicker` = `SortMenu` with three periods, `InfoNote`, `whiteBox`).
- Styles come from the database function `style_snapshot`; the operations with output from `analytics_snapshot`.
- **Top bars stay solid white while scrolling (Ken, 2026-12-23):** no tint, shadow or blur. The theme sets `scrolledUnderElevation: 0`; never raise it on a screen.

## Floating buttons, keyboard and cursor (Ken, 2026-12-24)
- **No blank strip** around the bottom buttons of a redesigned page or above the keyboard. `ScreenFrame(redesigned: true)` lets the page scroll behind the actions and adds the room at its end; `actionsBar` is gone. Buttons there need a solid fill, and two of them go side by side (Reports).
- `ScreenFrame` measures how much of the page the keyboard really covers (the tabs are covered first). Don't use `viewInsets.bottom` directly inside a page with tabs.
- `KeyboardCloser` (`lib/core/widgets/keyboard_closer.dart`, around the whole app) takes the cursor out of any text box on a tap outside or the phone's Back. Nothing to add per text box. Tests: `test/keyboard_test.dart`.

## Fixes from the design-rules review (Ken, 2026-12-24)
- **Loading (Ken, 2026-12-24: every employee and admin screen):** grey shapes (`Skeleton`, `lib/core/widgets/skeleton.dart`; `columns: 2` for number cards) in the size of the real cards, never a spinner on a page. `OutputState` and `AdminState` have `hasData` (the data was read once) and `firstLoad`: until then no ₱0.00, no counts and no "nothing yet"; after a failed first read only the message and Try again. `LoadedPart` (Analytics, Reports) takes its own `skeleton`. There the shapes show at once and stay at least 0.7 s (`LoadedPart.atLeast`, `Skeleton(atOnce: true)`; Ken: they must be noticeable), also after choosing another period; pulling down or a live update keeps the numbers. A spinner stays only inside a working button.
- **Unsaved Profile changes:** a tab, the phone's Back and the X of Dina's page ask first (`ProfileScreenState.confirmLeave`, the tabs through a GlobalKey in `home_shell.dart`).
- A saved line scrolls above the floating Add output button (`_showChangedRow`). An open payment request always shows in the week card of Your Output.
- `ChoiceSwitch` can have icons (Cash, GCash). Notifications name their work day.
- Sign-up request status and "Make your own password" use `AuthFrame` (no GPT draft; designed by Claude); `shortHeader: true` = lower header for a long form.
- **Pop-ups with a list, employees and admin (Ken, 2026-12-24):** as tall as the list, up to a fixed size; then the size stays and the list scrolls. Open them with `showRedesignPopup(list: true)` (`kListPopupMaxHeight`, 606 dp = about 5 to 6 lines of Dina's or 7 of an employee's day; smaller on a short phone). In a request's day the date, times and total stay (held sideways the total scrolls too). Forms don't use it.
- **Loading screen of Log in and Log out (Ken, 2026-12-24):** `lib/features/auth/session_curtain.dart`, over every page and pop-up. `AuthController` runs the change behind it with `sessionCurtainProvider.notifier.cover(...)`, at least 1 second. It starts only after the password or Google was accepted; when Log out fails (offline) it goes away at once so the message shows.
- Paid history on an employee's page shows the 3 newest payments, then See all / Show fewer (Ken, 2026-12-24). Cards with a ⋯ menu: name and style in one column beside the 48 dp menu, so no gap between them.
- Tests: `test/design_rules_test.dart`.

## App start-up speed (Ken, 2026-12-17)
- `main()` loads only SharedPreferences before `runApp`; Supabase starts in the background (`lib/core/startup/backend_ready.dart`, `backendReadyProvider`) while the loading screen shows. Anything that talks to Supabase at start must `await ref.read(backendReadyProvider.future)` first (AuthController._restore does). Never put slow work (network, Supabase) back before `runApp`: it keeps Android's logo screen up.

## Loading data (Ken, 2026-12-17)
- Riverpod 3 retries failed providers silently, which showed an endless spinner (Job role on Sign up). The app's `ProviderScope` sets `retry: (_, _) => null` (tests too): a failure must show a plain message and **Try again**. Requests that need Supabase at start await `backendReadyProvider` first and use a timeout (15 s). Debug builds may show the technical error under the message.

## Audit fixes (Ken's decisions, 2026-12-24)
- **Deactivated with unpaid work:** the server turns the recorded days into a payment request; Dina sees the person with a "Deactivated" badge and pays. `AdminState.employee(id)` never throws; use `e.active` for counts of today's workers.
- **Two phones on one day:** the second phone's lines join the same day (also after Time out, until payment is requested). Every queued action has `at` (when it was typed); always send it.
- **A server rule is final, only a missing connection is tried again:** `mapError` gives `notAccepted` for any database rule without its own text, so the queue never gets stuck. A refused line names the work ("Tell Dina"). New server codes need a line in `mapError`.
- A paid line keeps its paid price. The snapshots hold only payments of the last 10 days (`paidHistoryDays`; the server's `paid_shown_from()` must follow it).
- Nothing of the app goes into a Google backup (`data_extraction_rules.xml`). Release builds need `android/key.properties` (README, "Release signing key"); never the debug key.
- Tests: `test/audit_fixes_test.dart` (also the real repositories against a pretend server).

## Switched-off or deleted operations (Ken, 2026-12-26)
- A saved line keeps its own `operationId`: always use it for that line, never look it up by name (a new operation can have the name of a deleted one). Dina's Add missing line uses `AdminEmployee.catalogOn(day)` = in use now + what was still on when that day started. Tests: `test/switched_off_test.dart`.

## Images of styles and operations (Ken, 2026-12-26)
- `lib/features/catalog_image/`: `ViewImageButton` at the RIGHT of every row of the Style and Operation lists (also Dina's), only the small word View, green with an image and grey without (Ken, 2026-12-26), always there; the names are bold, their numbers not; without an image it opens "No image yet". `CatalogImagePage` = pinch, + / -, double tap, drag. `CatalogImageStore` downloads an image at the first View only and keeps it on the phone (one per style or operation). Paths come with the catalog (`OutputCatalog.styleImages`, `images`). Tests: `test/catalog_image_test.dart`.

## Check for updates (Ken, 2026-12-26)
- Profile (employees and Dina) > Check for updates: `lib/features/update/`. It reads `version.json` of the website (written by the website's workflow with every release), never GitHub's API: that allows only 60 questions an hour per internet address, and homes and phones here share one.
- **Inside the app, never the browser (Ken, 2026-12-26; from 1.0.3):** `UpdateController` downloads the file of `pitarde/dinas-garments` (goes on where it stopped) while the person works; `UpdateStrip` (around the whole app, pushes the page down, covers nothing) shows the progress, then Update; `UpdateInstaller.kt` = Android's own installer: the app closes and is replaced. The phone asks once to allow it; before Android 12 it also asks before each update. The app does not open by itself afterwards (Android forbids it).
- The strip lies outside the pages: no tooltips or dialogs in it.
- To try it for real: a release build with a lower `--build-name` on an emulator (`-read-only`), it then installs the newest release.
- Every new version: raise `version:` in `pubspec.yaml` (also the number after `+`) and rewrite `release-notes.md` (short lines for employees, English, a line with `---`, Filipino). The release tag is `v` + the version.
- While it checks, the pop-up shows a loading circle, not grey shapes (Ken, 2026-12-26; exception to the skeleton rule).
- Tests: `test/update_test.dart`, `test/update_download_test.dart`.

## Project rules
- **Terms and Privacy (Ken, 2026-12-24):** `lib/features/legal/` (`legal_text.dart` = the text in English and Filipino, not in the ARB files). Linked from Log in, Sign up, Make your own password and Profile (employees and Dina). The text must stay TRUE: when the app starts to keep, show or send something else, change both languages and `legalUpdated`. Tests: `test/legal_test.dart`.
- **Time in opens at 5:00 AM** (`timeInOpensHour = 5`, database `time_in_opens()`), one Time in per day. The testing switch and "Allow time in again" were removed for real use (Ken, 2026-12-24).
- **SECURITY – account data separation (Ken, M4-09, 2026-12-21, "save this always"):** accounts on the same phone never see each other's data. Every provider/cache with a person's data watches `signedInUserIdProvider` (`lib/features/auth/auth_controller.dart`), phone copies are stored under that person's id, and async work stops when the account changes (`_gen` guard in OutputController / AdminController). New per-user data needs a test that switches accounts on one device (see the M4-09 test in `test/widget_test.dart`).
- **Text box limits (Ken, 2026-12-17):** every text box sets `maxLength: FieldLimits.<kind>` and `buildCounter: nearLimitCounter` (`lib/core/widgets/common.dart`): name 60, email 50, mobile and GCash 13 ("0917 123 4567": 11 digits, spaced while typing), address 100, password 64, code 10, reason 200, search 60 – at or below the database limits. The counter shows only from 80% of the limit. New text boxes must do the same.
- Three separate folders/repos: `D-Garments-System-Documentation` = documentation only; this folder = Android app (GitHub pitarde/D-Garments-System-Application); `D-Garments-System-SuperAdmin` = Super Admin web portal (React + Vite in its `portal/` folder since 2026-12-17, Netlify; GitHub pitarde/D-Garments-System-Super_Admin).
- Rules, limits and texts exist in both projects (portal: `portal/src/lib/models.js`, `portal/src/i18n/*.json`): when you change one here, make the same change in the portal.
- **Screens (2026-12-22):** employees' bottom bar = Record Input · Your Output · History · Profile; Dina's = Home · Requests · Employees · Analytics (with Reports); Profile is the round button at the top right. Output code in `lib/features/output/`, Dina's in `lib/features/admin/`, analytics and reports in `lib/features/insights/`; the data comes from Supabase, the Sample repositories are for tests only. Never show a money amount without a real rate ("Pending").
- **Texts with 2 or more fill-ins** need `@key` placeholders in `app_en.arb`, or the generator sorts the values alphabetically.
- Flutter 3.50: import `package:material_ui/material_ui.dart` (not flutter/material); `GlobalCupertinoLocalizations` comes from `package:cupertino_ui/cupertino_ui.dart`.
- Supabase URL + publishable key (+ app: `GOOGLE_WEB_CLIENT_ID`) come from git-ignored `env.json` (`--dart-define-from-file=env.json`). Never use the secret key or DB password in the app.
- Free software and services only.
- Commit and push only when the user asks.
- The user tests on their own Android phone (USB debugging) in VS Code.
