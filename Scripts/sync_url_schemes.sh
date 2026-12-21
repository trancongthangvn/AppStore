#!/bin/bash
# Tự động đồng bộ `customURLScheme` trong CustomAppsCatalog.swift -> LSApplicationQueriesSchemes (Info.plist).
# Thêm app mới vào catalog là scheme của nó tự được khai báo khi build, không cần sửa Info.plist.
set -euo pipefail

CATALOG="${SRCROOT}/Core/Store/CustomAppsCatalog.swift"
PLIST="${DERIVED_FILE_DIR}/GeneratedURLSchemes.plist"
PB=/usr/libexec/PlistBuddy
mkdir -p "$DERIVED_FILE_DIR"

# Lấy scheme từ các dòng `customURLScheme: "xxx://"` (bỏ '://', bỏ trùng; dòng comment // bị loại).
schemes=$(grep -E '^[[:space:]]*customURLScheme:[[:space:]]*"' "$CATALOG" \
  | sed -E 's/^[^"]*"([^"]*)".*/\1/' | sed -E 's#:.*$##' | sed -E 's/[[:space:]]//g' \
  | grep -v '^$' | sort -u || true)

rm -f "$PLIST"
printf '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0"><dict/></plist>\n' > "$PLIST"
$PB -c "Add :LSApplicationQueriesSchemes array" "$PLIST"

count=0
while IFS= read -r s; do
  [ -z "$s" ] && continue
  $PB -c "Add :LSApplicationQueriesSchemes: string $s" "$PLIST"
  count=$((count + 1))
done <<< "$schemes"

echo "LSApplicationQueriesSchemes: $count scheme"
if [ "$count" -gt 50 ]; then
  echo "warning: iOS chỉ cho tối đa 50 scheme trong LSApplicationQueriesSchemes (hiện $count)"
fi
