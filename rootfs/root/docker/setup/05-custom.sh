#!/usr/bin/env bash
# shellcheck shell=bash
# - - - - - - - - - - - - - - - - - - - - - - - - -
##@Version           :  202612241232-git
# @@Author           :  CasjaysDev
# @@Contact          :  CasjaysDev <docker-admin@casjaysdev.pro>
# @@License          :  WTFPL
# @@Copyright        :  Copyright 2026 CasjaysDev
# @@Created          :  Thu Dec 24 12:32:05 PM EST 2026
# @@File             :  05-custom.sh
# @@Description      :  script to run custom
# @@Changelog        :  newScript
# @@TODO             :  Refactor code
# @@Other            :  N/A
# @@Resource         :  N/A
# @@Terminal App     :  yes
# @@sudo/root        :  yes
# @@Template         :  templates/dockerfiles/init_scripts/05-custom.sh
# - - - - - - - - - - - - - - - - - - - - - - - - -
# shellcheck disable=SC1001,SC1003,SC2001,SC2003,SC2016,SC2031,SC2090,SC2115,SC2120,SC2155,SC2199,SC2229,SC2317,SC2329
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set bash options
set -eo pipefail
if [ "$DEBUGGER" = "on" ]; then
  echo "Enabling debugging"
  set -x$DEBUGGER_OPTIONS
fi
# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set env variables
exitCode=0

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Predefined actions

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Main script
# The 8-dev and 9-dev variants install the CasjaysDev development toolchain
case "$IMAGE_VERSION" in
8-dev | 9-dev)
  echo "Setting up dev system"
  # The installers may replace the image's own helpers, so keep copies to restore
  keep_dir="$(mktemp -d)"
  for helper in pkmgr copy symlink healthcheck entrypoint.sh; do
    [ -f "/usr/local/bin/$helper" ] && cp -pf "/usr/local/bin/$helper" "$keep_dir/$helper"
  done
  rm -f "/usr/local/bin/pkmgr"
  # Individual steps may fail; only the final package install decides the result
  dev_status=0
  (
    set +e
    [ "$IMAGE_VERSION" = "8-dev" ] && rm -f /etc/yum.repos.d/*crb*.repo 2>/dev/null
    bash -c "$(curl -q -LSsf "https://github.com/casjay-base/rhel/raw/main/root/.local/bin/fetch-repo-file")"
    if [ "$IMAGE_VERSION" = "8-dev" ]; then
      # EL8 names the CRB repository PowerTools
      sed -i 's|/crb|/powertools|Ig; s|\[casjay-os-crb\]|[casjay-os-powertools]|g; s|AlmaLinux CRB|AlmaLinux PowerTools|g' /etc/yum.repos.d/*.repo 2>/dev/null
      rm -f /etc/yum.repos.d/*crb*.repo 2>/dev/null
      dnf clean all 2>/dev/null
      # EL8 rpm cannot parse a third-party certification on the casjay key, so import a minimal copy
      key_home="$(mktemp -d)"
      curl -q -LSsf "https://github.com/rpm-devel/casjay-release/raw/main/ZREPO/EL/keys/RPM-GPG-KEY-casjay" |
        GNUPGHOME="$key_home" gpg -q --import 2>/dev/null
      GNUPGHOME="$key_home" gpg --armor --export-options export-minimal --export E70A033248EA029281079CA73E3407BDC1D9BA04 >"$key_home/casjay.asc"
      rpm --import "$key_home/casjay.asc"
      rm -rf "$key_home"
      # These repos have no EL8 aarch64 content, and every dnf call spends minutes retrying them
      if [ "$(uname -m)" = "aarch64" ]; then
        sed -i -E '/^\[casjay-(elrepo|elrepo-kernel|elrepo-extras|gf)\]$/,/^$/ s/^enabled=1/enabled=0/' /etc/yum.repos.d/*.repo
      fi
    fi
    # The redirector picks mirrors with broken certificates, so use the master site while building
    sed -i 's|//download\.fedoraproject\.org/pub/epel/|//dl.fedoraproject.org/pub/epel/|g' /etc/yum.repos.d/*.repo
    [ ! -d "/usr/local/share/CasjaysDev/scripts" ] &&
      git clone -q https://github.com/casjay-dotfiles/scripts "/usr/local/share/CasjaysDev/scripts" &&
      /usr/local/share/CasjaysDev/scripts/install.sh
    dnf module -y reset php
    dnf module -y install "php:remi-$PHP_VERSION"
    pkg="$(curl -q -LSsf "https://github.com/pkmgr/rhel/raw/main/lists/development.list")"
    # One argument per package name, so --skip-broken can drop only the unavailable ones
    read -r -d '' -a dev_packages <<<"$pkg"
    [ "${#dev_packages[@]}" -gt 0 ] && yum install -yy --skip-broken "${dev_packages[@]}"
  ) || dev_status=$?
  sed -i 's|//dl\.fedoraproject\.org/pub/epel/|//download.fedoraproject.org/pub/epel/|g' /etc/yum.repos.d/*.repo
  for helper in "$keep_dir"/*; do
    [ -f "$helper" ] || continue
    rm -f "/usr/local/bin/${helper##*/}"
    cp -pf "$helper" "/usr/local/bin/${helper##*/}"
  done
  rm -rf "$keep_dir"
  if [ "$dev_status" -ne 0 ]; then
    echo "Failed to install the development packages" >&2
    exit 1
  fi
  ;;
esac

# - - - - - - - - - - - - - - - - - - - - - - - - -
# Set the exit code
exitCode=$?
# - - - - - - - - - - - - - - - - - - - - - - - - -
exit $exitCode
# - - - - - - - - - - - - - - - - - - - - - - - - -
# ex: ts=2 sw=2 et filetype=sh
# - - - - - - - - - - - - - - - - - - - - - - - - -
