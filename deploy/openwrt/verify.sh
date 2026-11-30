#!/bin/sh
# Pinned upstream v1.12.1 ARM64; no network and no untrusted execution.
set -eu
[ "$#" -eq 2 ] || exit 2
[ "$(sha256sum "$1" | cut -d ' ' -f1)" = 0ece1cd20d8f5be155431056232e84428e12ae6ea5f2327ccf35cb87be04858b ]
[ "$(sha256sum "$2" | cut -d ' ' -f1)" = 395a91982b223d0e68f5cbb0ebd33500175eb3bb2f7c2bf54be8c9c188b0104d ]
umask 077
tmp=$(mktemp -d /tmp/tf-verify.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
(printf '\060\052\060\005\006\003\053\145\160\003\041\000'; printf '%s\n' 'bP7NiKgkGYPrGf03hYHGEhM/nW1ZiXyfx6ewvLVXkLw=' | openssl base64 -d) > "$tmp/pub.der"
openssl base64 -d -in "$2" -out "$tmp/sig"
printf 'trackferry\n1.12.1\nlinux/arm64\n%s\n' 0ece1cd20d8f5be155431056232e84428e12ae6ea5f2327ccf35cb87be04858b > "$tmp/msg"
openssl pkeyutl -verify -pubin -keyform DER -inkey "$tmp/pub.der" -rawin -in "$tmp/msg" -sigfile "$tmp/sig"
