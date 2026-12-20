#!/bin/zsh
# build/Kün.app uygulamasını derler. `./build.sh zip` dağıtım zip'ini de hazırlar.
set -euo pipefail
cd "${0:A:h}"
APP=build/Kün.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/"
cp Kun.icns "$APP/Contents/Resources/"
swiftc -O -target arm64-apple-macos14.0 -import-objc-header Sources/IOAVService.h \
  Sources/*.swift -o "$APP/Contents/MacOS/Kun"
# Sabit sertifika, macOS'un verdiği izni yeni sürümlerde de korur. Sertifika yoksa geçici imza atılır.
IDENTITY="Kun Signing"
security find-identity -p codesigning | grep -q "\"$IDENTITY\"" || IDENTITY=-
codesign --force --timestamp=none --sign "$IDENTITY" "$APP"
echo "Hazır: $PWD/$APP"

if [[ "${1:-}" == zip ]]; then
  ZIP="build/Kun-$(plutil -extract CFBundleShortVersionString raw Info.plist).zip"
  rm -f "$ZIP"
  ditto -c -k --keepParent "$APP" "$ZIP"
  echo "Hazır: $PWD/$ZIP"
fi
