#!/usr/bin/env bash
# Download the SQLite amalgamation into vendor/. Stops at the first failure,
# so a failed download or extraction fails this step, not a later compile.
set -euo pipefail

SQLITE_ZIP_URL=https://www.sqlite.org/2024/sqlite-amalgamation-3450300.zip
SQLITE_DIR=sqlite-amalgamation-3450300

mkdir -p vendor
curl -fL -o sqlite-amalgamation.zip "$SQLITE_ZIP_URL"

# unzip is not on every machine (GitHub's Windows runner images dropped it
# from Git Bash in December 2026), so fall back to Python's zipfile module.
if command -v unzip >/dev/null 2>&1; then
  unzip -q sqlite-amalgamation.zip
elif command -v python3 >/dev/null 2>&1 && python3 -c 'import zipfile' 2>/dev/null; then
  python3 -m zipfile -e sqlite-amalgamation.zip .
elif command -v python >/dev/null 2>&1 && python -c 'import zipfile' 2>/dev/null; then
  python -m zipfile -e sqlite-amalgamation.zip .
else
  echo "vendor.sh: need unzip or Python to extract sqlite-amalgamation.zip" >&2
  exit 1
fi

mv "$SQLITE_DIR"/* vendor/
rmdir "$SQLITE_DIR"
rm sqlite-amalgamation.zip
