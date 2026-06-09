Dr.AI Navbar Patch: Replace NFC with Analyze PDF

I could not repack the full uploaded project here because the uploaded ZIP contains an inner RAR archive, and this environment cannot extract RAR v5 archives. This patch package gives you a safe local script to apply the requested change in your own extracted Dr.Ai-main project.

What it does:
1. Changes navbar item text from NFC to Analyze PDF.
2. Changes NFC icon to PDF icon.
3. Replaces NFC screen in nav list with ReportAnalyzerScreen.
4. Adds the report analyzer import if missing.
5. Optionally removes flutter_nfc_kit from pubspec.yaml only when you run the optional cleanup command.

How to use:
1. Extract your project normally on Windows.
2. Put apply_navbar_patch.py inside the Dr.Ai-main folder.
3. Open PowerShell inside Dr.Ai-main.
4. Run:
   python apply_navbar_patch.py
5. Then run:
   flutter clean
   flutter pub get
   flutter run

If you want to remove NFC dependency from APK build after confirming no NFC screen is used anywhere, run:
   python apply_navbar_patch.py --remove-nfc-dependency
   flutter clean
   flutter pub get
   flutter build apk --debug --target-platform android-arm64

APK output:
build\app\outputs\flutter-apk\app-debug.apk
