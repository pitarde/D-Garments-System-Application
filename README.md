# D-Garments App (Android)

Mobile app of **Dina's Garments Piece-Rate Management System** for Employees (inside and outside) and the Admin (Dina).

- Flutter (Android), Riverpod, Supabase, Drift (offline), English + Filipino.
- The Super Admin web portal is a separate project: `D-Garments-System-SuperAdmin`.
- System documentation and project memory: `D-Garments-System-Documentation` (docs folder, GitHub pitarde/D-Garments-System-Documentation) and the Google Doc linked in its `SECOND_BRAIN.md`.

## Run
1. Copy `env.example.json` to `env.json` and fill in the Supabase URL, the publishable key and the Google **Web** client ID (never the secret key). Setup steps: `Sprint-1-Setup-Guide.md` in the docs folder.
2. Connect an Android phone with USB debugging on.
3. In VS Code, run **D-Garments App (Android)**, or:
   `flutter run --dart-define-from-file=env.json`
