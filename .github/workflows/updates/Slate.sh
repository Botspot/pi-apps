#!/bin/bash

version=$(get_release jamesccupps/Slate)
arm64_url="https://github.com/jamesccupps/Slate/releases/download/v${version}/slate-linux-arm64.deb"

source $GITHUB_WORKSPACE/.github/workflows/update_github_script.sh
