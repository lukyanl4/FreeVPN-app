#!/bin/bash
# Builds build/android/bin/freevpn.apk. The repo is flat, so folders are recreated here.
set -e
cd "$(dirname "$0")"
D=build/android
mkdir -p $D/src/java/app/vpntrial $D/assets $D/res/mipmap-xxxhdpi
cp core.js $D/src/core.js
cp ui.js $D/src/app.js
cp MainActivity.java $D/src/java/app/vpntrial/
cp android-index.html $D/assets/index.html
cp android-icon.png $D/res/mipmap-xxxhdpi/ic_launcher.png
cp AndroidManifest.xml build.mjs package.json $D/
cat > $D/build.sh <<'INNER'
set -e
cd "$(dirname "$0")"
[ -d node_modules ] || npm install
node build.mjs
J=/usr/lib/android-sdk/platforms/android-23/android.jar
rm -rf obj bin; mkdir -p obj bin
javac --release 8 -classpath $J -d obj src/java/app/vpntrial/*.java
dalvik-exchange --dex --min-sdk-version=26 --output=bin/classes.dex obj
aapt package -f -M AndroidManifest.xml -S res -A assets -I $J --min-sdk-version 26 --target-sdk-version 34 -0 arsc -F bin/raw.apk
(cd bin && aapt add raw.apk classes.dex >/dev/null)
zipalign -f -p 4 bin/raw.apk bin/aligned.apk
[ -f release.keystore ] || keytool -genkeypair -keystore release.keystore -storepass vpntrial -keypass vpntrial -alias k -keyalg RSA -keysize 2048 -validity 10000 -dname CN=vpntrial 2>/dev/null
apksigner sign --ks release.keystore --ks-pass pass:vpntrial --out bin/freevpn.apk bin/aligned.apk
apksigner verify --verbose bin/freevpn.apk | head -5
aapt dump badging bin/freevpn.apk | head -6
ls -la bin/freevpn.apk
INNER
bash $D/build.sh
