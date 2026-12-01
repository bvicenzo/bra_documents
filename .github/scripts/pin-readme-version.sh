#!/usr/bin/env bash
# Rewrites the `gem '<name>', '~> X.Y'` install snippet of the README to the major.minor of the version
# in the gem's version file.
#
# release-please's generic updater only rewrites full `X.Y.Z` versions, so it cannot keep a pessimistic
# `~> X.Y` constraint current. The gem name and the version file are read from release-please-config.json.
#
# usage: pin-readme-version.sh [README]
set -euo pipefail

readme="${1:-README.md}"
gem="$(jq -r '.packages["."]["package-name"]' release-please-config.json)"
version_file="$(jq -r '.packages["."]["version-file"]' release-please-config.json)"

version="$(sed -nE "s/.*VERSION = '([0-9]+\.[0-9]+)\.[0-9]+.*'.*/\1/p" "$version_file")"
if [ -z "$version" ]; then
  echo "Could not read the version from ${version_file}." >&2
  exit 1
fi

sed -i -E "s/(gem '${gem}', '~> )[0-9]+\.[0-9]+'/\1${version}'/" "$readme"
