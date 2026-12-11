#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if ! xcodebuild -version >/dev/null 2>&1; then
  echo "未找到完整 Xcode。请从 App Store 安装 Xcode，并执行："
  echo "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  exit 1
fi

if [[ -z "${DEVELOPMENT_TEAM:-}" ]]; then
  echo "请先设置你的 Apple 开发者 Team ID："
  echo "  export DEVELOPMENT_TEAM=ABCDE12345"
  exit 1
fi

VERSION="$(node -p "require('./package.json').version")"
BUILD="$(grep -o 'android:versionCode=\"[0-9]*\"' android/AndroidManifest.xml | grep -o '[0-9]*')"
ARCHIVE="build/ios/WeimoMusic.xcarchive"
EXPORT="build/ios/export"

mkdir -p build/ios
rm -rf "$ARCHIVE" "$EXPORT"

echo "==> 归档 未末音乐 ${VERSION} (${BUILD})"
xcodebuild \
  -project ios/WeimoMusic.xcodeproj \
  -scheme WeimoMusic \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" \
  MARKETING_VERSION="$VERSION" \
  CURRENT_PROJECT_VERSION="$BUILD" \
  DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" \
  -allowProvisioningUpdates \
  archive

sed "s/YOUR_TEAM_ID/${DEVELOPMENT_TEAM}/g" ios/ExportOptions.plist > build/ios/ExportOptions.plist

echo "==> 导出 IPA"
xcodebuild \
  -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportOptionsPlist build/ios/ExportOptions.plist \
  -exportPath "$EXPORT" \
  -allowProvisioningUpdates

IPA="$(find "$EXPORT" -name '*.ipa' -maxdepth 1 | head -1)"
if [[ -z "$IPA" ]]; then
  echo "没有找到导出的 IPA，请检查签名与 App Store Connect 配置。"
  exit 1
fi
echo "IPA: $IPA"

if [[ -n "${ASC_API_KEY:-}" && -n "${ASC_API_ISSUER:-}" ]]; then
  echo "==> 上传到 App Store Connect / TestFlight"
  xcrun altool --upload-app -f "$IPA" -t ios \
    --apiKey "$ASC_API_KEY" --apiIssuer "$ASC_API_ISSUER"
  echo "上传完成，稍后在 App Store Connect → TestFlight 添加测试员。"
else
  echo "未设置 ASC_API_KEY / ASC_API_ISSUER，已跳过上传。"
  echo "也可以直接用 Xcode → Window → Organizer 选择这个 Archive 上传。"
fi
