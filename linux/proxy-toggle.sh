#!/usr/bin/env bash
# ai-dev-proxy-toolkit: Linux / Ubuntu / Debian / NAS terminal & Docker proxy helper
# Usage:
#   source ./proxy-toggle.sh on  [http://127.0.0.1:7890]
#   source ./proxy-toggle.sh off
#   ./proxy-toggle.sh status
#   ./proxy-toggle.sh docker-snippet [http://127.0.0.1:7890]

DEFAULT_PROXY="${GSL_LOCAL_PROXY:-http://127.0.0.1:7890}"
DEFAULT_NO_PROXY="localhost,127.0.0.1,::1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,.local,.internal"

proxy_on() {
  local target="${1:-$DEFAULT_PROXY}"
  export http_proxy="$target"
  export https_proxy="$target"
  export all_proxy="$target"
  export HTTP_PROXY="$target"
  export HTTPS_PROXY="$target"
  export ALL_PROXY="$target"
  export no_proxy="$DEFAULT_NO_PROXY"
  export NO_PROXY="$DEFAULT_NO_PROXY"
  if command -v git >/dev/null 2>&1; then
    git config --global http.proxy "$target"
    git config --global https.proxy "$target"
  fi
  echo "[OK] Terminal & Git proxy enabled -> $target"
}

proxy_off() {
  unset http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY
  if command -v git >/dev/null 2>&1; then
    git config --global --unset http.proxy 2>/dev/null || true
    git config --global --unset https.proxy 2>/dev/null || true
  fi
  echo "[OK] Terminal & Git proxy disabled (direct mode)"
}

proxy_status() {
  echo "=== Environment Proxy Variables ==="
  echo "http_proxy : ${http_proxy:-<unset>}"
  echo "https_proxy: ${https_proxy:-<unset>}"
  echo "no_proxy   : ${no_proxy:-<unset>}"
  if command -v git >/dev/null 2>&1; then
    echo "git http.proxy : $(git config --global --get http.proxy 2>/dev/null || echo '<unset>')"
  fi
  echo "=== Connectivity & TTFB Check ==="
  for url in "https://api.github.com" "https://registry-1.docker.io/v2/" "https://www.google.com/generate_204"; do
    if command -v curl >/dev/null 2>&1; then
      out="$(curl -sS -o /dev/null --max-time 8 -w "HTTP %{http_code} | TTFB %{time_starttransfer}s" "$url" 2>&1 || echo "FAILED")"
      printf "  %-38s -> %s\n" "$url" "$out"
    fi
  done
}

docker_snippet() {
  local target="${1:-$DEFAULT_PROXY}"
  cat <<EOF
# Run as root to configure dockerd daemon proxy without touching SSH or routing tables:
sudo mkdir -p /etc/systemd/system/docker.service.d
sudo tee /etc/systemd/system/docker.service.d/http-proxy.conf >/dev/null <<'CONF'
[Service]
Environment="HTTP_PROXY=${target}"
Environment="HTTPS_PROXY=${target}"
Environment="NO_PROXY=${DEFAULT_NO_PROXY}"
CONF
sudo systemctl daemon-reload
sudo systemctl restart docker
sudo systemctl show --property=Environment docker
EOF
}

case "${1:-status}" in
  on) proxy_on "${2:-$DEFAULT_PROXY}" ;;
  off) proxy_off ;;
  status) proxy_status ;;
  docker-snippet) docker_snippet "${2:-$DEFAULT_PROXY}" ;;
  *)
    echo "Usage: source $0 {on [proxy_url]|off} | $0 {status|docker-snippet [proxy_url]}" >&2
    return 1 2>/dev/null || exit 1
    ;;
esac
