#!/usr/bin/env bash
set -euo pipefail

SERVER="${1:-192.168.5.253}"
HOSTNAME_VALUE="${2:-$(hostname)}"
LISTEN_PORT="${3:-10050}"
ZBX_MAJOR="7.0"

echo "Zabbix Agent install"
echo "  Server   : ${SERVER}"
echo "  Hostname : ${HOSTNAME_VALUE}"
echo "  Port     : ${LISTEN_PORT}"
echo

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Please run as root (sudo)."
  exit 1
fi

install_rhel() {
  local releasever
  releasever="$(rpm -E %{rhel})"
  rpm -Uvh "https://repo.zabbix.com/zabbix/${ZBX_MAJOR}/rhel/${releasever}/x86_64/zabbix-release-latest.el${releasever}.noarch.rpm" || true
  dnf -y install zabbix-agent || yum -y install zabbix-agent
}

install_debian() {
  apt-get update
  apt-get -y install curl wget gnupg2 ca-certificates
  wget -q "https://repo.zabbix.com/zabbix-official-repo.key" -O /tmp/zabbix.key
  gpg --dearmor -o /usr/share/keyrings/zabbix-official-repo.gpg </tmp/zabbix.key || true
  . /etc/os-release
  wget -q "https://repo.zabbix.com/zabbix/${ZBX_MAJOR}/${ID}/pool/main/z/zabbix-release/zabbix-release_latest+${ID}${VERSION_ID}_all.deb" -O /tmp/zabbix-release.deb \
    || wget -q "https://repo.zabbix.com/zabbix/${ZBX_MAJOR}/${ID}/pool/main/z/zabbix-release/zabbix-release_latest_7.0+${ID}${VERSION_ID}_all.deb" -O /tmp/zabbix-release.deb
  dpkg -i /tmp/zabbix-release.deb
  apt-get update
  apt-get -y install zabbix-agent
}

if command -v dnf >/dev/null 2>&1 || command -v yum >/dev/null 2>&1; then
  install_rhel
elif command -v apt-get >/dev/null 2>&1; then
  install_debian
else
  echo "Unsupported distro. Install zabbix-agent manually."
  exit 1
fi

CONF="/etc/zabbix/zabbix_agentd.conf"
if [[ ! -f "$CONF" ]]; then
  echo "Config not found: $CONF"
  exit 1
fi

sed -i \
  -e "s/^Server=.*/Server=${SERVER}/" \
  -e "s/^ServerActive=.*/ServerActive=${SERVER}/" \
  -e "s/^Hostname=.*/Hostname=${HOSTNAME_VALUE}/" \
  -e "s/^#\?ListenPort=.*/ListenPort=${LISTEN_PORT}/" \
  "$CONF"

# Ensure keys exist even if commented differently
grep -q '^Server=' "$CONF" || echo "Server=${SERVER}" >>"$CONF"
grep -q '^ServerActive=' "$CONF" || echo "ServerActive=${SERVER}" >>"$CONF"
grep -q '^Hostname=' "$CONF" || echo "Hostname=${HOSTNAME_VALUE}" >>"$CONF"

systemctl enable zabbix-agent
systemctl restart zabbix-agent
systemctl --no-pager --full status zabbix-agent || true

echo
echo "Done."
echo "Next: in Zabbix UI create host"
echo "  Host name : ${HOSTNAME_VALUE}"
echo "  Agent IP  : <IP of this machine>"
echo "  Port      : ${LISTEN_PORT}"
echo "  Template  : Linux by Zabbix agent"
