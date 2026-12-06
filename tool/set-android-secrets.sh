#!/usr/bin/env bash
# One-off: store the Android signing key in this GitHub repo's Actions secrets,
# so the Release workflow can sign builds. Reads the keystore made in
# ~/.config/optical-release/ and sends it to GitHub (encrypted there); nothing
# is printed. Run it yourself:  tool/set-android-secrets.sh
set -euo pipefail

dir="${OPTICAL_RELEASE_DIR:-$HOME/.config/optical-release}"
props="$dir/key.properties"
repo="${1:-Sayantand938/optical}"
[[ -f "$dir/optical-release.jks" && -f "$props" ]] || { echo "No keystore in $dir" >&2; exit 1; }

get() { grep "^$1=" "$props" | cut -d= -f2- | tr -d '\n'; }

base64 -w0 "$dir/optical-release.jks" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$repo"
get storePassword | gh secret set ANDROID_KEYSTORE_PASSWORD --repo "$repo"
get keyPassword   | gh secret set ANDROID_KEY_PASSWORD      --repo "$repo"
get keyAlias      | gh secret set ANDROID_KEY_ALIAS         --repo "$repo"

echo "Done. Secrets now set on $repo:"
gh secret list --repo "$repo"
