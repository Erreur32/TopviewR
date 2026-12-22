#!/usr/bin/env bash
# Tags the images that build.yml pushed by digest. Usage: publish-images.sh version|latest
#   version  set vX.Y.Z; an image that already exists is kept, never rewritten
#   latest   move latest, nvidia and the btop version tags, only for the newest release
# Env: TAG (release that was built), IMAGE, OLD_IMAGE, DIGEST, DIGEST_NVIDIA, BTOP, DATE, GH_TOKEN
set -euo pipefail

# HTTP status of a tag in the registry
tag_status() {
	local host=${1%%/*} repo=${1#*/} token
	token=$(curl -fsS -u "$GITHUB_ACTOR:$GH_TOKEN" "https://$host/token?service=$host&scope=repository:$repo:pull" | jq -r .token)
	curl -sS -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $token" \
		-H 'Accept: application/vnd.oci.image.index.v1+json' "https://$host/v2/$repo/manifests/$2"
}

digest_of() { docker buildx imagetools inspect --format '{{.Manifest.Digest}}' "$1"; }

set_version() { # image digest suffix
	local status
	status=$(tag_status "$1" "$TAG$3")
	case "$status" in
		200) echo "$1:$TAG$3 already published, kept" ;;
		404) docker buildx imagetools create -t "$1:$TAG$3" "$1@$2" ;;
		*) echo "::error::$1:$TAG$3: the registry answered $status"; exit 1 ;;
	esac
}

move_tags() { # image digest suffix main-tag
	local want=$2 tag got
	# a release promotes its version image; the weekly rebuild promotes the image it just built
	[ "$GITHUB_REF_TYPE" != tag ] || want=$(digest_of "$1:$TAG$3")
	# main-tag last: it is the one that announces an update
	for tag in "$BTOP$3" "$BTOP-$DATE$3" "$4"; do
		docker buildx imagetools create -t "$1:$tag" "$1@$want"
		got=$(digest_of "$1:$tag")
		[ "$got" = "$want" ] || { echo "::error::$1:$tag is $got, expected $want"; exit 1; }
	done
	echo "$1:$4 is $want"
}

case "${1:-}" in
	version)
		set_version "$IMAGE" "$DIGEST" ''
		set_version "$OLD_IMAGE" "$DIGEST" ''
		set_version "$IMAGE" "$DIGEST_NVIDIA" -nvidia
		;;
	latest)
		# on its own line: if GitHub does not answer, stop here instead of trusting $TAG
		released=$("$(dirname "$0")/newest-release.sh")
		# pre-releases do not match, so they never move anything
		newest=$(printf '%s\n' "$released" "$TAG" | grep -xE 'v[0-9]+\.[0-9]+\.[0-9]+' | sort -V | tail -n 1)
		if [ "$TAG" != "$newest" ]; then
			echo "::notice::$TAG is not the newest release ($newest): latest does not move"
			exit 0
		fi
		move_tags "$IMAGE" "$DIGEST" '' latest
		move_tags "$OLD_IMAGE" "$DIGEST" '' latest
		move_tags "$IMAGE" "$DIGEST_NVIDIA" -nvidia nvidia
		;;
	*) echo "usage: $0 version|latest" >&2; exit 2 ;;
esac
