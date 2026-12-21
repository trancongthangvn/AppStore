#!/usr/bin/env bash
# Archive + export + upload AppStore clone to TestFlight.
# Usage: TEAM_ID=XXXXXXXXXX ASC_KEY_ID=XXXX ASC_ISSUER_ID=uuid scripts/deploy-tf.sh [--build N] [--no-upload]
# API key file must exist at ~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8
set -euo pipefail
cd "$(dirname "$0")/.."

: "${TEAM_ID:?set TEAM_ID}"
: "${ASC_KEY_ID:?set ASC_KEY_ID}"
: "${ASC_ISSUER_ID:?set ASC_ISSUER_ID}"
KEY_FILE="$HOME/.appstoreconnect/private_keys/AuthKey_${ASC_KEY_ID}.p8"
[ -f "$KEY_FILE" ] || { echo "Missing $KEY_FILE"; exit 1; }

BUILD=""; UPLOAD=1
while [ $# -gt 0 ]; do
  case "$1" in
    --build) BUILD="$2"; shift 2;;
    --no-upload) UPLOAD=0; shift;;
    *) echo "unknown arg $1"; exit 1;;
  esac
done

PBX=AppStore.xcodeproj/project.pbxproj
if [ -z "$BUILD" ]; then
  CUR=$(grep -m1 'CURRENT_PROJECT_VERSION' "$PBX" | tr -dc '0-9')
  BUILD=$((CUR + 1))
fi
sed -i '' "s/CURRENT_PROJECT_VERSION = [0-9]*;/CURRENT_PROJECT_VERSION = $BUILD;/" "$PBX"
echo "==> Build number: $BUILD"

# Ten "App Store" bi Apple tu choi (loi 90129): ban tai len dung "AppStore".
# Du an giu bundle com.duykhanh.AppStore de cai may that; ban TestFlight doi bundle luc archive.
OUT=build; rm -rf "$OUT"; mkdir -p "$OUT"
DEST=export; [ "$UPLOAD" = 1 ] && DEST=upload
sed -e "s/__TEAM__/$TEAM_ID/" -e "s/__DEST__/$DEST/" scripts/ExportOptions.plist.template > "$OUT/ExportOptions.plist"

AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$KEY_FILE" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")

echo "==> Archive"
xcodebuild archive -project AppStore.xcodeproj -scheme AppStore -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$OUT/AppStore.xcarchive" \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  PRODUCT_BUNDLE_IDENTIFIER=appstore.people.vn INFOPLIST_KEY_ITSAppUsesNonExemptEncryption=NO \
  INFOPLIST_KEY_CFBundleDisplayName=AppStore \
  "${AUTH[@]}"

echo "==> Export ($DEST)"
xcodebuild -exportArchive -archivePath "$OUT/AppStore.xcarchive" \
  -exportOptionsPlist "$OUT/ExportOptions.plist" -exportPath "$OUT/export" "${AUTH[@]}"

echo "==> Done. Build $BUILD $([ "$UPLOAD" = 1 ] && echo uploaded to App Store Connect || echo exported to $OUT/export)"
