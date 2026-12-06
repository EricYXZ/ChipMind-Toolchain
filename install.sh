#!/usr/bin/env bash
# Download and run the authenticated ChipMind Agent installer.
install_chipmind() {
  local installer
  if ! command -v gh >/dev/null; then
    echo 'Install GitHub CLI (https://cli.github.com/) and run gh auth login with a ChipMind collaborator account.' >&2
    return 1
  fi
  if ! installer=$(gh api --hostname github.com -H 'Accept: application/vnd.github.raw+json' 'repos/EricYXZ/ChipMind-Agent/contents/install.sh?ref=main'); then
    echo 'Could not fetch the installer. Run gh auth login --hostname github.com with a ChipMind collaborator account.' >&2
    return 1
  fi
  bash -c "$installer"
}
install_chipmind
