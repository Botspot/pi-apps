#!/bin/bash

version="$(wget -qO- https://getwacup.com/preview/ | grep -F '<p id="download">' | tr '<>' '\n' | grep -o 'href=.*\.exe"' | sed 's/href="\.\///g ; s/_x86.exe"//g')"
armhf_url="https://getwacup.com/preview/${version}_x86.exe"
arm64_url="https://getwacup.com/preview_x64/${version}_x64.exe"

source $GITHUB_WORKSPACE/.github/workflows/update_github_script.sh
