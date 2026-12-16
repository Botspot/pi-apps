#!/bin/bash

# Talk2PC Desktop releases are tagged vX.Y.Z, while the arm64 package is named
# talk2pcdesktop_X.Y.Z-<build>_arm64.deb (the Debian version from pubspec.yaml).
# Read the asset name and its SHA-256 from the release API instead of deriving
# them from the tag, and validate the future URI naming convention before
# letting update_github_script.sh bump the version line in install-64.

fail_update() {
  warning "$1"
  echo '![badge-warning][badge-warning]'" $1" >> /tmp/failed_apps
  exit 0
}

release_json="$(curl -s --header "Authorization: token ${GH_PERSONAL_ACCESS_TOKEN}" \
  "https://api.github.com/repos/panjianghao/talk2pc-desktop-releases/releases/latest")"
tag="$(printf '%s' "$release_json" | jq -r '.tag_name // empty')"

if [[ ! "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  fail_update "Talk2PC Desktop: latest release tag '$tag' does not match the expected vX.Y.Z format."
fi

arm64_assets="$(printf '%s' "$release_json" | jq -c '[.assets[]? | select(.name | endswith("_arm64.deb"))]')"
arm64_count="$(printf '%s' "$arm64_assets" | jq -r 'length')"
if [ "$arm64_count" != "1" ]; then
  fail_update "Talk2PC Desktop: expected exactly one *_arm64.deb asset in release ${tag}, found ${arm64_count:-none}."
fi

tag_version="${tag#v}"
asset_name="$(printf '%s' "$arm64_assets" | jq -r '.[0].name')"
if [[ "$asset_name" != "talk2pcdesktop_${tag_version}-"*"_arm64.deb" ]]; then
  fail_update "Talk2PC Desktop: release ${tag} asset '${asset_name}' does not match talk2pcdesktop_${tag_version}-<build>_arm64.deb."
fi

online_version="${asset_name#talk2pcdesktop_}"
online_version="${online_version%_arm64.deb}"
build_number="${online_version#"${tag_version}-"}"
if [[ ! "$build_number" =~ ^[0-9]+$ ]]; then
  fail_update "Talk2PC Desktop: release ${tag} asset '${asset_name}' has an unexpected build suffix."
fi
online_sha256="$(printf '%s' "$arm64_assets" | jq -r '.[0].digest // empty' | sed 's/^sha256://')"
if [[ ! "$online_sha256" =~ ^[0-9a-f]{64}$ ]]; then
  fail_update "Talk2PC Desktop: release ${tag} asset '${asset_name}' has no valid SHA-256 digest in the GitHub API."
fi

# Values consumed by update_github_script.sh
# shellcheck disable=SC2034
webVer="$online_version"
arm64_url="https://github.com/panjianghao/talk2pc-desktop-releases/releases/download/${tag}/${asset_name}"

current_version="$(sed -nE 's/^version=([^[:space:]]+).*/\1/p' install-64 | head -n1)"

if [ "$current_version" != "$online_version" ]; then
  validate_url "$arm64_url" || fail_update "Talk2PC Desktop: upstream file ${arm64_url} does not exist."
  sed -i "s/^deb_sha256=.*/deb_sha256=\"${online_sha256}\"/" install-64 \
    || fail_update "Talk2PC Desktop: failed to update deb_sha256 in install-64."
fi

# shellcheck source=/dev/null
source "$GITHUB_WORKSPACE/.github/workflows/update_github_script.sh"
