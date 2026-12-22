#!/usr/bin/env bash
# Prints the highest published vX.Y.Z release (drafts and pre-releases ignored). Env: GH_TOKEN
set -euo pipefail
gh release list --repo "$GITHUB_REPOSITORY" --limit 200 --exclude-drafts --exclude-pre-releases --json tagName --jq '.[].tagName' |
	grep -xE 'v[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -n 1
