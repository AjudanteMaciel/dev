#!/usr/bin/env bash
set -euo pipefail

mode="${1:-status}"
case "$mode" in status|pull|push|--install-timer) ;; *) echo "Uso: $0 status|pull|push|--install-timer" >&2; exit 2 ;; esac
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$mode" == --install-timer ]]; then
  units="$HOME/.config/systemd/user"
  mkdir -p -- "$units"
  cat > "$units/dev-workspace-sync.service" <<EOF
[Unit]
Description=Import local development configuration into repository
[Service]
Type=oneshot
ExecStart=/usr/bin/bash "$root/linux/sync.sh" pull
EOF
  cat > "$units/dev-workspace-sync.timer" <<'EOF'
[Unit]
Description=Import development configuration every 15 minutes
[Timer]
OnBootSec=2min
OnUnitActiveSec=1h
[Install]
WantedBy=timers.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable --now dev-workspace-sync.timer
  exit
fi
source /etc/os-release
case "${ID:-}" in
  arch) distro=arch ;;
  nixos) distro=nixos ;;
  steamos) distro=steamos ;;
  ubuntu) distro=ubuntu-wsl ;;
  *) echo "Distribuição sem configuração cadastrada: ${ID:-desconhecida}" >&2; exit 1 ;;
esac

sync_file() {
  local repo="$1" local_file="$2" source destination
  if [[ "$mode" == push ]]; then source="$repo"; destination="$local_file"
  else source="$local_file"; destination="$repo"; fi
  if [[ ! -f "$source" ]]; then echo "Ausente: $source"; return; fi
  if [[ -f "$destination" ]] && cmp -s -- "$source" "$destination"; then return; fi
  if [[ "$mode" == status ]]; then echo "Diferente: ${repo#"$root"/}"; return; fi
  mkdir -p -- "$(dirname -- "$destination")"
  cp -- "$source" "$destination"
  echo "$mode: ${repo#"$root"/}"
}

sync_file "$root/vscode/settings.json" "$HOME/.config/Code/User/settings.json"
if [[ "$distro" == ubuntu-wsl ]]; then
  sync_file "$root/linux/$distro/.bashrc" "$HOME/.bashrc"
  sync_file "$root/linux/$distro/.profile" "$HOME/.profile"
fi
