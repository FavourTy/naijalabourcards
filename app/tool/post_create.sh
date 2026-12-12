#!/bin/bash
# Run once, right after `flutter create --platforms=android,ios .`
# Sets the Android app name to "Hakito", lets release builds download fonts,
# and lets the app open the court's website. Safe to run more than once.
set -euo pipefail
cd "$(dirname "$0")/.."

M=android/app/src/main/AndroidManifest.xml
if [ ! -f "$M" ]; then
  echo "No $M yet. Run: flutter create --org com.favourty --project-name hakito --platforms=android,ios ."
  exit 1
fi

perl -0pi -e 's/android:label="hakito"/android:label="Hakito"/' "$M"
grep -q 'android.permission.INTERNET' "$M" || \
  perl -0pi -e 's/(<manifest[^>]*>)/$1\n    <uses-permission android:name="android.permission.INTERNET"\/>/' "$M"
grep -q 'android:scheme="https"' "$M" || \
  perl -0pi -e 's/<queries>/<queries>\n        <intent>\n            <action android:name="android.intent.action.VIEW" \/>\n            <data android:scheme="https" \/>\n        <\/intent>/' "$M"

echo "Android: name set to Hakito, internet and website links allowed."
grep -q '<string>Hakito</string>' ios/Runner/Info.plist && echo "iOS: display name is Hakito." \
  || echo "iOS: open ios/Runner/Info.plist and set CFBundleDisplayName to Hakito."
