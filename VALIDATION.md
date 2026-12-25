# Validation

What was tested on real hardware, and what was not. A green CI run is
not on-device verification.

- AX3600: not yet verified on hardware; latest stable 20 (2026-12-24).
  Build status: see Actions.

Base: AgustinLorenzo/openwrt, kernel 7.3, NSS 12.5 PPE.
SQM: sqm-scripts (software), not sqm-scripts-nss — this base/feed has
no sqm-scripts-nss package (see config comment).
Adblock: anti_ad / AdGuard / yoyo / disconnect, fetch uclient-fetch.
