#!/usr/bin/env bash
# Cut a release: tool/release.sh 0.2.0
#
# Moves the "Unreleased" changelog entries under the new version, sets the
# version in pubspec.yaml, commits, and tags vX.Y.Z. It does not push; it
# prints the command, so you can look first. Pushing the tag runs the Release
# workflow, which builds the apps and publishes the GitHub release.
set -euo pipefail

version="${1:-}"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]]; then
  echo "usage: tool/release.sh X.Y.Z   (for example 0.2.0, or 1.0.0-rc.1)" >&2
  exit 1
fi
tag="v$version"

cd "$(git rev-parse --show-toplevel)"

[[ "$(git branch --show-current)" == "main" ]] || { echo "Switch to main first." >&2; exit 1; }
[[ -z "$(git status --porcelain)" ]] || { echo "The working tree is not clean; commit or stash first." >&2; exit 1; }
git rev-parse "$tag" >/dev/null 2>&1 && { echo "Tag $tag already exists." >&2; exit 1; }
grep -q '^## \[Unreleased\]' CHANGELOG.md || { echo "CHANGELOG.md has no [Unreleased] section." >&2; exit 1; }

# Something must be listed under Unreleased.
unreleased="$(awk '/^## \[Unreleased\]/{on=1;next} on&&/^## \[/{exit} on{print}' CHANGELOG.md)"
[[ -n "$(echo "$unreleased" | tr -d '[:space:]')" ]] || { echo "Nothing under [Unreleased] to release." >&2; exit 1; }

# The Android build number only ever goes up (the workflow computes the same).
core="${version%%-*}"
IFS=. read -r major minor patch <<< "$core"
code=$((major * 10000 + minor * 100 + patch))

today="$(date +%Y-%m-%d)"
tmp="$(mktemp)"
awk -v v="$version" -v d="$today" '
  /^## \[Unreleased\]/ { print; print ""; print "## [" v "] - " d; next }
  { print }
' CHANGELOG.md > "$tmp" && mv "$tmp" CHANGELOG.md

sed -i -E "s/^version:.*/version: $version+$code/" pubspec.yaml

git add CHANGELOG.md pubspec.yaml
git commit -q -m "Release $tag"
git tag -a "$tag" -m "Optical $version"

echo "Committed and tagged $tag. To publish it:"
echo "  git push origin main --follow-tags"
