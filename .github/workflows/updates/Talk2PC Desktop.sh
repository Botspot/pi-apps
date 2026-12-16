#!/bin/bash

# Release assets: talk2pcdesktop_<version>_arm64.deb (e.g. v1.1.5 -> talk2pcdesktop_1.1.5_arm64.deb).
version=$(get_release panjianghao/talk2pc-desktop-releases)
arm64_url="https://github.com/panjianghao/talk2pc-desktop-releases/releases/download/v${version}/talk2pcdesktop_${version}_arm64.deb"

source "$GITHUB_WORKSPACE/.github/workflows/update_github_script.sh"
