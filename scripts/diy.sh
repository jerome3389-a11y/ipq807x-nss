#!/bin/bash
# DIY script for ipq807x-nss (run by the workflow's
# "Load custom configuration" step, inside the cloned base tree).
#
# What it does, and only this:
#   2. Fetch Argon theme + argon-config (latest master, like the
#      CR880X project; recorded in third-party-sources.txt).
#   4. Proxy core latest release : the
#      packages feed lags, so resolve the latest release on every
#      build and rewrite the feed package's PKG_VERSION + PKG_HASH
#      in place; recorded in third-party-sources.txt.
#   5. Sysctl tunings: NOT here — files/etc/sysctl.conf overlay
#      (it replaces the base-files file; see section 5).
#   6. Fork rc.local additions (LRU_GEN enable + noatime remount).
#
# Standing rule : ALL plugins and
# software use the LATEST version on every build, automatically.
# That is why Argon and the proxy core are both
# fetched at their latest on every build (master / latest release),
# never a pinned commit. The base tree and the NSS feed stay PINNED
# (reproducible core); the other feeds float to their branch HEAD
# on every build .
#
# The proxy is managed in LuCI (homeproxy, fetched in section 3);
# no PassWall.
#
# What it deliberately does NOT do: no LAN IP change (192.168.1.1;
# hostname ZWRT is set by files/etc/init.d/zwrt-boot),
# no LuCI "Built by" injection, no log/cpufreq forcing (the target
# files do not exist in the pinned tree — see §8), no CPU voltage
# change, no GCC 13 pin, no MULTI_PROFILE, no sbwml golang fetch
# (the packages feed's Go already satisfies the proxy core — see §4).
#
# Helpers fetch_source / replace_checked are this project's own
# (verified clone + marker check + resolved-commit recording;
# fail-loud text replacement with before/after verification).
# They implement the same fetch-and-verify pattern as the clone
# helpers in the other ZWRT projects. fetch_source gains an optional 6th argument:
# a pinned commit the fetched HEAD must equal.

set -Eeuo pipefail
trap 'status=$?; printf "ERROR: command failed at line %s (exit %s): %s\n" "$LINENO" "$status" "$BASH_COMMAND" >&2; exit "$status"' ERR

fetch_source() {
    local url="$1"
    local destination="$2"
    local marker="$3"
    local ref="$4"
    local env_name="$5"
    local pinned="${6:-}"
    local actual_commit

    if [[ ! "$env_name" =~ ^[A-Z][A-Z0-9_]*$ ]]; then
        printf 'Invalid environment variable name for %s: %s\n' "$url" "$env_name" >&2
        return 1
    fi

    printf 'Fetching latest %s from %s into %s\n' "$ref" "$url" "$destination"
    rm -rf "$destination"
    git init --quiet "$destination"
    git -C "$destination" remote add origin "$url"
    if ! git -C "$destination" fetch --depth=1 origin "$ref"; then
        printf 'Failed to fetch %s from %s\n' "$ref" "$url" >&2
        return 1
    fi
    git -C "$destination" checkout --quiet --detach FETCH_HEAD

    actual_commit="$(git -C "$destination" rev-parse HEAD)"

    if [ ! -f "$destination/$marker" ]; then
        printf 'Source %s is missing expected file: %s\n' "$url" "$marker" >&2
        return 1
    fi

    # Pinned sources must resolve to exactly the recorded commit;
    # a drift fails the build instead of silently changing the image.
    if [ -n "$pinned" ] && [ "$actual_commit" != "$pinned" ]; then
        printf 'PIN MISMATCH for %s: fetched %s, expected %s\n' "$url" "$actual_commit" "$pinned" >&2
        return 1
    fi

    printf 'Resolved %s to %s\n' "$url" "$actual_commit"
    printf '%s=%s\n' "$env_name" "$actual_commit" >> "$GITHUB_ENV"
}

# replace_checked file before after expression [allow-before]
# Mixed state (before and after both present) must not pass: after
# the sed, before must be gone, or a second unconverted occurrence
# ships silently. Sole exception class: before is a generic pattern
# that also matches the after text (q6_region reg value); those
# call sites pass allow-before explicitly. Audited 2026-12-24:
# every other call site's before does not match its after text.
replace_checked() {
    local file="$1"
    local before="$2"
    local after="$3"
    local expression="$4"
    local allow_before="${5:-}"

    if [ ! -f "$file" ]; then
        printf 'Required file not found: %s\n' "$file" >&2
        return 1
    fi

    if grep -Eq -- "$before" "$file"; then
        sed -i -E "$expression" "$file"
    elif ! grep -Eq -- "$after" "$file"; then
        printf 'Expected text not found in %s: %s\n' "$file" "$before" >&2
        return 1
    fi

    if ! grep -Eq -- "$after" "$file"; then
        printf 'Replacement did not take effect in %s: %s\n' "$file" "$after" >&2
        return 1
    fi

    if [ "$allow_before" != "allow-before" ] && grep -Eq -- "$before" "$file"; then
        printf 'Before text remains after replacement in %s: %s\n' "$file" "$before" >&2
        return 1
    fi
}

# --- 2. Argon theme + config (latest master, CR880X convention) ---
# Not in the base feeds; cloned into package/ (NOT feeds/luci/):
# the build system picks up package/ automatically, while a manual
# clone into feeds/ warns "No feed for package" and the symbols get
# dropped by defconfig (this failed CR880X run #2). Recorded
# in third-party-sources.txt by the
# workflow step that calls this script.
rm -rf package/luci-theme-argon package/luci-app-argon-config
fetch_source https://github.com/jerrykuku/luci-theme-argon package/luci-theme-argon Makefile master ARGON_THEME_COMMIT
fetch_source https://github.com/jerrykuku/luci-app-argon-config package/luci-app-argon-config Makefile master ARGON_CONFIG_COMMIT
# Slim (2026-12-24): argon LUCI_DEPENDS hard-pulls +wget-ssl (sole
# OpenSSL consumer on 50xx; ~2.15MiB compressed with libopenssl3).
# uclient-fetch is already an argon dep and provides the wget
# alternative the online-update script calls (60xx runs that way).
# Strip the token fail-loud: absent/ambiguous upstream shape fails.
# Guard class B->C (2026-12-24): +wget-ssl is only the edit
# precondition (equivalent conditional forms accepted); the
# protected result (uclient-fetch in manifest, wget-ssl
# absent) is asserted by check.py artifact, not by shape.
grep -Eq 'LUCI_DEPENDS.*\+([A-Za-z0-9_]+:)?wget-ssl' package/luci-theme-argon/Makefile || { echo "::error::argon edit target changed: no wget-ssl dependency form to strip"; exit 1; }
sed -i -E 's/ \+([A-Za-z0-9_]+:)?wget-ssl//' package/luci-theme-argon/Makefile
grep -Eq 'LUCI_DEPENDS.*wget-ssl' package/luci-theme-argon/Makefile && { echo "::error::argon edit target changed: wget-ssl dependency remains after strip"; exit 1; }
echo "=== argon wget-ssl dependency stripped (uclient-fetch fetcher) ==="

# --- 3. homeproxy + arpbind (ImmortalWrt luci feed only) ---
# Neither package exists in the AgustinLorenzo/openwrt luci feed
# (verified 2026-12-15); both live in immortalwrt/luci. Sparse-clone
# just those two application dirs into package/ and fix their
# ../../luci.mk include for the package/ location.
rm -rf /tmp/immortalwrt-luci package/luci-app-homeproxy package/luci-app-arpbind
git clone --depth 1 --branch master --filter=blob:none --sparse https://github.com/immortalwrt/luci.git /tmp/immortalwrt-luci
git -C /tmp/immortalwrt-luci sparse-checkout set applications/luci-app-homeproxy applications/luci-app-arpbind
cp -a /tmp/immortalwrt-luci/applications/luci-app-homeproxy package/luci-app-homeproxy
cp -a /tmp/immortalwrt-luci/applications/luci-app-arpbind package/luci-app-arpbind
sed -i 's|include ../../luci.mk|include $(TOPDIR)/feeds/luci/luci.mk|' \
    package/luci-app-homeproxy/Makefile package/luci-app-arpbind/Makefile
grep -q 'feeds/luci/luci.mk' package/luci-app-homeproxy/Makefile
grep -q 'feeds/luci/luci.mk' package/luci-app-arpbind/Makefile
HOMEPROXY_COMMIT="$(git -C /tmp/immortalwrt-luci rev-parse HEAD)"
export HOMEPROXY_COMMIT
if [ -n "${GITHUB_ENV:-}" ]; then
    printf 'HOMEPROXY_COMMIT=%s\n' "$HOMEPROXY_COMMIT" >> "$GITHUB_ENV"
fi
printf 'homeproxy+arpbind from immortalwrt/luci @ %s\n' "$HOMEPROXY_COMMIT"
# --- 4. Proxy core latest release  ---
# The proxy core comes from the packages feed (net/sing-box), whose
# version lags (1.12.25 at the feed tip, while the latest release is
# newer). The user ordered all plugins/software to use the latest
# version on every build, so this step resolves the latest release
# on every build (via the /releases/latest redirect — a plain web
# request, no API and no rate limit) and rewrites the feed package's
# PKG_VERSION + PKG_HASH in place. The build then downloads that
# exact tarball via the package's own PKG_SOURCE_URL and verifies it
# against the new hash.
# The feed's Go satisfies the core's go.mod requirement, so no
# golang fetch is needed.
# Fails loudly if the latest version cannot be resolved, the tarball
# cannot be downloaded/hashed, or the Makefile update does not take
# effect. The resolved version is recorded in third-party-sources.txt
# via SINGBOX_VERSION.
SINGBOX_MAKEFILE="feeds/packages/net/sing-box/Makefile"
if [ ! -f "$SINGBOX_MAKEFILE" ]; then
    printf 'Required file not found: %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
SINGBOX_LATEST_URL="$(curl -fsSL -o /dev/null -w '%{url_effective}' https://github.com/SagerNet/sing-box/releases/latest)"
SINGBOX_VERSION="${SINGBOX_LATEST_URL##*/v}"
if [ -z "$SINGBOX_VERSION" ] || [ "$SINGBOX_VERSION" = "$SINGBOX_LATEST_URL" ]; then
    printf 'Failed to resolve latest sing-box release from %s\n' "$SINGBOX_LATEST_URL" >&2
    exit 1
fi
SINGBOX_TARBALL="$(mktemp)"
if ! curl -fsSL -o "$SINGBOX_TARBALL" "https://codeload.github.com/SagerNet/sing-box/tar.gz/v${SINGBOX_VERSION}"; then
    printf 'Failed to download sing-box %s tarball\n' "$SINGBOX_VERSION" >&2
    rm -f "$SINGBOX_TARBALL"
    exit 1
fi
SINGBOX_HASH="$(sha256sum "$SINGBOX_TARBALL" | awk '{print $1}')"
rm -f "$SINGBOX_TARBALL"
if [ -z "$SINGBOX_HASH" ]; then
    printf 'Failed to hash sing-box %s tarball\n' "$SINGBOX_VERSION" >&2
    exit 1
fi
if ! grep -Eq '^PKG_VERSION:=' "$SINGBOX_MAKEFILE"; then
    printf 'PKG_VERSION line not found in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
if ! grep -Eq '^PKG_HASH:=' "$SINGBOX_MAKEFILE"; then
    printf 'PKG_HASH line not found in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
sed -i -E "s/^PKG_VERSION:=.*/PKG_VERSION:=${SINGBOX_VERSION}/" "$SINGBOX_MAKEFILE"
sed -i -E "s/^PKG_HASH:=.*/PKG_HASH:=${SINGBOX_HASH}/" "$SINGBOX_MAKEFILE"
if ! grep -Fq "PKG_VERSION:=${SINGBOX_VERSION}" "$SINGBOX_MAKEFILE"; then
    printf 'sing-box PKG_VERSION update did not take effect in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
if ! grep -Fq "PKG_HASH:=${SINGBOX_HASH}" "$SINGBOX_MAKEFILE"; then
    printf 'sing-box PKG_HASH update did not take effect in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
printf 'sing-box latest: %s (sha256 %s)\n' "$SINGBOX_VERSION" "$SINGBOX_HASH"
printf 'SINGBOX_VERSION=%s\n' "$SINGBOX_VERSION" >> "$GITHUB_ENV"

# --- 5. Sysctl tunings live in files/etc/sysctl.conf (overlay) ---
# The overlay replaces the base-files sysctl.conf in the image, so
# writing sysctl here would be silently overwritten. Do not add
# set_sysctl back; edit the overlay file instead.

# --- 6. Project rc.local additions (fail loudly if the target is absent) ---
# This project's own ensure_rc_command: each command is inserted
# before 'exit 0' exactly once (idempotent on re-runs). The target
# package/base-files/files/etc/rc.local EXISTS in the pinned tree
# and ends with 'exit 0' (verified 2026-11-05), so a missing file
# or a missing 'exit 0' fails the build instead of silently
# skipping the tuning. This does NOT create
# rc.local if it is absent — a missing rc.local means the tree
# changed, and that must fail loudly.
ensure_rc_command() {
    local command="$1"
    local rc_local="package/base-files/files/etc/rc.local"

    if [ ! -f "$rc_local" ]; then
        printf 'Required file not found: %s\n' "$rc_local" >&2
        return 1
    fi

    if ! grep -Fqx -- "$command" "$rc_local"; then
        if ! grep -Fqx 'exit 0' "$rc_local"; then
            printf 'Expected exit 0 in %s\n' "$rc_local" >&2
            return 1
        fi
        sed -i "/^exit 0$/i $command" "$rc_local"
    fi

    grep -Fqx -- "$command" "$rc_local"
}

ensure_rc_command 'echo 7 > /sys/kernel/mm/lru_gen/enabled'
ensure_rc_command 'mount -o remount,noatime,nodiratime /'

# --- 7. Tunings NOT applied (targets absent in the pinned tree) ---
# Log settings (circular, size 64) and the cpufreq performance
# governor are SKIPPED, not silently skipped: the upstream steps guard
# them with `if [ -f ... ]` and print "Skipping…" when the file is
# absent. In the pinned base tree there is NO
# package/base-files/files/etc/config/ directory at all, so both
# targets (etc/config/system, etc/config/cpufreq) are absent and
# the upstream steps would have been no-ops on this tree. If a later
# base-tree bump adds those files, add the tunings here with
# replace_checked (fail loud), not with an if-guard.
# Also deliberately NOT added: other projects' branding injections,
# GCC version pins, CPU voltage tweaks, MULTI_PROFILE (one config
# per device + matrix covers it).

# --- 8. sing-box naive outbound must stay off (2026-12-24) ---
# This project's packages feed (AgustinLorenzo, same sing-box
# Makefile as openwrt/packages master) has no naive outbound and no
# libcronet at all, unlike immortalwrt packages master where the
# full variant forces naive on via def_bool y (+7.9MB uncompressed
# libcronet on ipq60xx build 42). roy does not want the naive
# protocol. A default-off naive option appearing upstream is fine;
# a forced-on one (def_bool y stanza, unconditional
# with_naive_outbound tag, unconditional libcronet dependency)
# fails the build here instead of silently shipping libcronet.
if awk '/config [A-Z_]*NAIVE[A-Z_]*/{f=1; next} f && /def_bool y|default y/{found=1} f && /^$/{f=0} END{exit !found}' "$SINGBOX_MAKEFILE"; then
    printf 'sing-box naive symbol forced on (def_bool/default y) in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
if grep -F 'with_naive_outbound' "$SINGBOX_MAKEFILE" | grep -qvF '$(if $(CONFIG_'; then
    printf 'sing-box with_naive_outbound tag is unconditional in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
if grep -F 'libcronet' "$SINGBOX_MAKEFILE" | grep -qvE 'NAIVE[A-Z_]*:libcronet'; then
    printf 'sing-box libcronet dependency is unconditional in %s\n' "$SINGBOX_MAKEFILE" >&2
    exit 1
fi
printf 'sing-box naive outbound off, no libcronet in %s\n' "$SINGBOX_MAKEFILE"

# --- 9. sing-box unused build tags stay off (2026-12-24) ---
# roy does not want tailscale/cloudflared/openvpn/openconnect/acme/
# usbip/dhcp in sing-box. This feed gates every full-variant tag on
# a SINGBOX_WITH_* config symbol (only tailscale defaults y), and
# configs/xiaomi_ax3600.config pins all seven off explicitly. That
# pin only works while upstream keeps the tags conditional: if a
# removed tag ever becomes a hardcoded GO_PKG_TAGS line, fail here
# instead of silently shipping it. Retained tags (quic/utls/gvisor/
# clash_api/wireguard) must stay conditional-or-default-y symbols.
for tag in with_tailscale with_cloudflared with_openvpn with_openconnect with_acme with_usbip with_dhcp; do
    if grep -F "$tag" "$SINGBOX_MAKEFILE" | grep -qvF '$(if $(CONFIG_SINGBOX_WITH_'; then
        printf 'sing-box removed tag %s is not config-conditional in %s\n' "$tag" "$SINGBOX_MAKEFILE" >&2
        exit 1
    fi
    if ! grep -Fq ",${tag})" "$SINGBOX_MAKEFILE"; then
        printf 'sing-box removed tag %s conditional missing in %s; layout changed\n' "$tag" "$SINGBOX_MAKEFILE" >&2
        exit 1
    fi
done
printf 'sing-box unused tags config-conditional and pinned off in %s\n' "$SINGBOX_MAKEFILE"

echo "=== DIY OK ==="
