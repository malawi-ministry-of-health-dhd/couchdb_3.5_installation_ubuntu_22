#!/bin/bash
##########################################################
######### OFFLINE COUCHDB 3.5 INSTALLER          #########
######### Ubuntu 24.04 (noble) — no internet.     #######
##########################################################
#
# This folder installs Apache CouchDB 3.5.2.1 on Ubuntu 24.04 completely
# offline. It bundles CouchDB and its SpiderMonkey (libmozjs-115) dependency;
# every other dependency (libicu74, libssl3t64, libtinfo6, zlib1g, curl, ...)
# ships with the standard Ubuntu 24.04 base install, so nothing is downloaded.

set -e

# Work from the directory that holds this script, regardless of the caller's cwd.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ "$(id -u)" -ne 0 ]; then
  echo "This installer needs root. Re-run with: sudo bash install.sh"
  exit 1
fi

# --- Sanity check: this bundle targets Ubuntu 24.04 (noble) -----------------
CODENAME=""
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  CODENAME="${VERSION_CODENAME:-${UBUNTU_CODENAME:-}}"
fi
if [ -n "$CODENAME" ] && [ "$CODENAME" != "noble" ]; then
  echo "WARNING: this bundle is built for Ubuntu 24.04 (noble), but this system"
  echo "         reports '$CODENAME'. Installation may fail with dependency errors."
  echo "         Press Ctrl-C to abort, or wait 5 seconds to continue anyway..."
  sleep 5
fi

echo "############################################################"
echo "# Installing CouchDB 3.5 offline (Ubuntu 24.04 / noble)"
echo "############################################################"

# --- Remove any previous CouchDB (no network needed) ------------------------
systemctl stop couchdb 2>/dev/null || true
dpkg --purge couchdb 2>/dev/null || true

# --- Install every .deb in this folder at once ------------------------------
# Passing all packages to a single dpkg call lets it sort out the install
# order between CouchDB and its bundled libmozjs dependency.
echo ">> Installing packages with dpkg (offline)..."
dpkg -i "$SCRIPT_DIR"/*.deb || true

# --- Configure anything left unconfigured, strictly offline -----------------
# --no-download guarantees this never reaches the network; if it reports a
# missing dependency, that dependency is genuinely absent from the base OS.
echo ">> Resolving/configuring dependencies (offline)..."
apt-get -f install --no-download -y || dpkg --configure -a || true

# --- Enable auto-start on boot ----------------------------------------------
systemctl enable couchdb 2>/dev/null || true

echo
echo "Done. Verify with:  curl -X GET localhost:5984"
