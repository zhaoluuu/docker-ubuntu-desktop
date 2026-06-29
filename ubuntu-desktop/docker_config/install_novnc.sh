#!/bin/sh
NOVNC_VERSION=1.6.0
GITHUB_PROXY_PREFIX=${GITHUB_PROXY_PREFIX:-https://gh-proxy.com/}
# install turbovnc
wget -q -O- https://packagecloud.io/dcommander/turbovnc/gpgkey | gpg --dearmor >/etc/apt/trusted.gpg.d/TurboVNC.gpg
wget -O /etc/apt/sources.list.d/TurboVNC.list "${GITHUB_PROXY_PREFIX}https://raw.githubusercontent.com/TurboVNC/repo/main/TurboVNC.list"
apt-get update
apt-get install -y turbovnc
rm /etc/apt/sources.list.d/TurboVNC.list
# install novnc
curl -fsSL "${GITHUB_PROXY_PREFIX}https://github.com/novnc/noVNC/archive/v${NOVNC_VERSION}.tar.gz" | tar -xzf - -C /opt
mv -f "/opt/noVNC-${NOVNC_VERSION}" /opt/noVNC
ln -snf /opt/noVNC/vnc.html /opt/noVNC/index.html
curl -fsSL "${GITHUB_PROXY_PREFIX}https://github.com/novnc/websockify/archive/refs/heads/master.tar.gz" | tar -xzf - -C /opt
mv -f /opt/websockify-master /opt/noVNC/utils/websockify
# config turbovnc
echo "xset s off && /usr/bin/startxfce4" > /opt/TurboVNC/bin/xstartup.turbovnc
