#!/usr/bin/env bash
# 百游 iOS 构建脚本（macOS + Xcode）
# 用法：
#   TEAM_ID=XXXX CODE_SIGN_IDENTITY="Apple Distribution" PROFILE_SPECIFIER="xxx" METHOD=app-store ./build_ios.sh
# 可选环境变量：
#   CONFIGURATION=Release（默认）
#   BUILD_NUMBER=1.1（默认不改 pbxproj，只透传 CURRENT_PROJECT_VERSION）
#   METHOD=development|ad-hoc|app-store|enterprise（默认 ad-hoc）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
WS="$ROOT/frameworks/runtime-src/proj.ios_mac/HLClient.xcworkspace"
SCHEME="HLClient-mobile"
CONFIGURATION="${CONFIGURATION:-Release}"
METHOD="${METHOD:-ad-hoc}"
TEAM_ID="${TEAM_ID:?需要 TEAM_ID（Apple 开发者 Team ID）}"
CODE_SIGN_IDENTITY="${CODE_SIGN_IDENTITY:-Apple Distribution}"
PROFILE_SPECIFIER="${PROFILE_SPECIFIER:-}"
ARCHIVE="$ROOT/build/ios/archive/$SCHEME.xcarchive"
EXPORT_DIR="$ROOT/build/ios/ipa"
EXP_OPTS="$ROOT/ExportOptions.plist"

if [ ! -d "$WS" ]; then
  echo "找不到 $WS"; exit 1
fi
if [ ! -d "$ROOT/frameworks/cocos2d-x/cocos" ]; then
  echo "缺少引擎源码 frameworks/cocos2d-x/cocos"; exit 1
fi

mkdir -p "$(dirname "$ARCHIVE")" "$EXPORT_DIR"

SIGN_ARGS=(DEVELOPMENT_TEAM="$TEAM_ID" CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="$CODE_SIGN_IDENTITY")
if [ -n "$PROFILE_SPECIFIER" ]; then
  SIGN_ARGS+=(PROVISIONING_PROFILE_SPECIFIER="$PROFILE_SPECIFIER")
else
  SIGN_ARGS=(DEVELOPMENT_TEAM="$TEAM_ID" CODE_SIGN_STYLE=Automatic CODE_SIGN_IDENTITY="$CODE_SIGN_IDENTITY")
fi

echo "==> archive"
xcodebuild -workspace "$WS" -scheme "$SCHEME" -configuration "$CONFIGURATION" -sdk iphoneos \
  -archivePath "$ARCHIVE" clean archive "${SIGN_ARGS[@]}" | tee "$ROOT/build/ios/archive.log"

# 生成/覆盖 ExportOptions.plist（按 METHOD 与签名材料）
cat > "$EXP_OPTS" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key>
  <string>$METHOD</string>
  <key>teamID</key>
  <string>$TEAM_ID</string>
  <key>signingStyle</key>
  <string>manual</string>
  <key>signingCertificate</key>
  <string>$CODE_SIGN_IDENTITY</string>
  <key>provisioningProfiles</key>
  <dict>
    <key>com.tencent.xin.97Y7AXZY6P</key>
    <string>$PROFILE_SPECIFIER</string>
  </dict>
  <key>compileBitcode</key>
  <false/>
  <key>stripSwiftSymbols</key>
  <true/>
  <key>uploadSymbols</key>
  <false/>
</dict>
</plist>
EOF

echo "==> export"
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$EXPORT_DIR" \
  -exportOptionsPlist "$EXP_OPTS" | tee "$ROOT/build/ios/export.log"

echo "==> done"
ls -la "$EXPORT_DIR"
