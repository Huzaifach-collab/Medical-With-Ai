from pathlib import Path
import re, argparse, sys

ROOT = Path.cwd()
nav_candidates = [
    ROOT / 'lib' / 'view' / 'screen' / 'nav_bar' / 'nav_bar_screen_.dart',
    ROOT / 'lib' / 'view' / 'screen' / 'nav_bar' / 'nav_bar_screen.dart',
]
nav = next((p for p in nav_candidates if p.exists()), None)
if not nav:
    print('ERROR: nav_bar_screen_.dart not found. Run this script from Dr.Ai-main project root.')
    sys.exit(1)

text = nav.read_text(encoding='utf-8', errors='ignore')
original = text

# Add report analyzer import. Relative path from lib/view/screen/nav_bar/ to lib/view/screen/report_analyzer/
report_import = "import '../report_analyzer/report_analyzer_screen.dart';"
if 'report_analyzer_screen.dart' not in text:
    lines = text.splitlines()
    insert_at = 0
    for i, line in enumerate(lines):
        if line.strip().startswith('import '):
            insert_at = i + 1
    lines.insert(insert_at, report_import)
    text = '\n'.join(lines) + ('\n' if original.endswith('\n') else '')

# Replace common NFC screen constructors in screen list.
replacements = {
    'NfcScreen()': 'ReportAnalyzerScreen()',
    'NFCScreen()': 'ReportAnalyzerScreen()',
    'NfcScreenMobile()': 'ReportAnalyzerScreen()',
    'NfcScreenWeb()': 'ReportAnalyzerScreen()',
    'const NfcScreen()': 'const ReportAnalyzerScreen()',
    'const NFCScreen()': 'const ReportAnalyzerScreen()',
    'const NfcScreenMobile()': 'const ReportAnalyzerScreen()',
    'const NfcScreenWeb()': 'const ReportAnalyzerScreen()',
}
for a,b in replacements.items():
    text = text.replace(a,b)

# Replace labels/titles.
text = re.sub(r"(['\"])NFC\1", r"'Analyze PDF'", text)
text = re.sub(r"(['\"])Nfc\1", r"'Analyze PDF'", text)
text = re.sub(r"(['\"])nfc\1", r"'Analyze PDF'", text)

# Replace icons.
text = text.replace('Icons.nfc', 'Icons.picture_as_pdf')
text = text.replace('Icons.contactless', 'Icons.picture_as_pdf')

# Remove obvious nfc screen imports if present and no class refs remain.
if all(x not in text for x in ['NfcScreen', 'NFCScreen', 'NfcScreenMobile', 'NfcScreenWeb']):
    text = re.sub(r"^import\s+['\"].*nfc.*['\"];\s*\n", '', text, flags=re.MULTILINE | re.IGNORECASE)

if text != original:
    backup = nav.with_suffix(nav.suffix + '.backup')
    if not backup.exists():
        backup.write_text(original, encoding='utf-8')
    nav.write_text(text, encoding='utf-8')
    print(f'UPDATED: {nav}')
    print(f'Backup saved: {backup}')
else:
    print('No navbar changes were made. File may already be updated or uses different names.')

parser = argparse.ArgumentParser()
parser.add_argument('--remove-nfc-dependency', action='store_true')
args = parser.parse_args()

if args.remove_nfc_dependency:
    pub = ROOT / 'pubspec.yaml'
    if pub.exists():
        ptxt = pub.read_text(encoding='utf-8', errors='ignore')
        new = re.sub(r"^\s*flutter_nfc_kit\s*:\s*.*\n", '', ptxt, flags=re.MULTILINE)
        if new != ptxt:
            pub.with_suffix('.yaml.backup').write_text(ptxt, encoding='utf-8')
            pub.write_text(new, encoding='utf-8')
            print('Removed flutter_nfc_kit from pubspec.yaml. Backup saved as pubspec.yaml.backup')
        else:
            print('flutter_nfc_kit dependency not found in pubspec.yaml')
    else:
        print('pubspec.yaml not found')

print('\nNext commands:')
print('flutter clean')
print('flutter pub get')
print('flutter run')
