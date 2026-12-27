#!/bin/sh
# Builds the noarch package into release-<version>/. Needs only rpmbuild, no Sailfish SDK.
set -eu
A=$(cd "$(dirname "$0")/.." && pwd); N=bt-ertm-fix; V=$(sed -n 's/^Version:[[:space:]]*//p' "$A/rpm/$N.spec")
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/SOURCES" "$T/s/$N-$V" "$A/release-$V"
cp -r "$A/bt-ertm-fix" "$A/systemd" "$A/app" "$A/LICENSE" "$T/s/$N-$V/"
tar -C "$T/s" --owner=0 --group=0 --numeric-owner -czf "$T/SOURCES/$N-$V.tar.gz" "$N-$V"
rpmbuild -bb "$A/rpm/$N.spec" --quiet --define "_topdir $T" \
  --define "distribution %{nil}" --define "_binary_payload w9.gzdio" --define "__os_install_post %{nil}" \
  --define "_defaultlicensedir /usr/share/licenses"
cp "$T"/RPMS/noarch/*.rpm "$A/release-$V/"
(cd "$A/release-$V" && sha256sum ./*.rpm > SHA256SUMS && ls -l)
