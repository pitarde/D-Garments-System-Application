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

## Release signing key
The released app is signed with a private key that only Ken has. It is made once and is **never** in Git. Without it a release build stops; `flutter run` (debug) works as always.

**In one step:** `powershell -ExecutionPolicy Bypass -File make-app.ps1` makes the key (random password), a backup folder in Documents and the app file. Or by hand:

1. Run `powershell -ExecutionPolicy Bypass -File android\make-signing-key.ps1` and choose a password. It makes `android/release.jks` and `android/key.properties` (both ignored by Git) and shows the SHA-1.
2. Build the app: `powershell -ExecutionPolicy Bypass -File build-release.ps1`. It makes `release/dinas-garments.apk`: one file for 32-bit and 64-bit phones.
3. Keep a copy of `release.jks` and the password in a safe place outside this PC. **If they are lost, the app can never be updated:** everyone must uninstall it and install a new one.
4. Google sign-in: in Google Cloud > APIs & Services > Credentials, create an OAuth client ID of type **Android** with package `com.dinasgarments.app` and the SHA-1.
