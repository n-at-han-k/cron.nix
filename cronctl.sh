#!/usr/bin/env bash
set -euo pipefail

UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

usage() {
  cat <<EOF
Usage: cronctl [command]

Commands:
  ls, (no args)                       List active cronctl timers
  add <name> <schedule> <cmd> [args]  Add and start a timer
  rm <name>                           Stop and remove a timer
  --help                              Show this help message

Examples:
  cronctl add backup "hourly" ./backup.sh
  cronctl add ping "*:0/30" /usr/bin/curl -s https://example.com
  cronctl rm backup
EOF
}

ensure_templates() {
  mkdir -p "$UNIT_DIR"

  cat <<EOF > "$UNIT_DIR/cronctl@.service"
[Unit]
Description=cronctl job (%i)

[Service]
Type=oneshot
Environment="PATH=$PATH"
EOF

  cat <<EOF > "$UNIT_DIR/cronctl@.timer"
[Unit]
Description=cronctl timer (%i)

[Timer]
Persistent=true

[Install]
WantedBy=timers.target
EOF
}

cmd_ls() {
  systemctl --user list-timers 'cronctl@*.timer' --all --no-pager
}

cmd_add() {
  if [ "$#" -lt 3 ]; then
    echo "Error: 'add' requires <name> <schedule> <command>" >&2
    exit 1
  fi

  local name="$1"
  local schedule="$2"
  shift 2

  if ! systemd-analyze calendar "$schedule" >/dev/null 2>&1; then
    echo "Error: Invalid systemd schedule '$schedule'" >&2
    exit 1
  fi

  local cmd="$1"
  shift
  if [ -f "$cmd" ]; then
    cmd="$(realpath "$cmd")"
  fi

  local exec_start
  exec_start=$(printf '%q ' "$cmd" "$@")

  ensure_templates

  mkdir -p "$UNIT_DIR/cronctl@$name.service.d"
  cat <<EOF > "$UNIT_DIR/cronctl@$name.service.d/override.conf"
[Service]
ExecStart=$exec_start
EOF

  mkdir -p "$UNIT_DIR/cronctl@$name.timer.d"
  cat <<EOF > "$UNIT_DIR/cronctl@$name.timer.d/override.conf"
[Timer]
OnCalendar=$schedule
EOF

  systemctl --user daemon-reload
  systemctl --user enable --now "cronctl@$name.timer"
  echo "Added '$name' ($schedule)"
}

cmd_rm() {
  if [ "$#" -lt 1 ]; then
    echo "Error: 'rm' requires <name>" >&2
    exit 1
  fi

  local name="$1"
  systemctl --user disable --now "cronctl@$name.timer" 2>/dev/null || true
  rm -rf "$UNIT_DIR/cronctl@$name.service.d" "$UNIT_DIR/cronctl@$name.timer.d"
  systemctl --user daemon-reload
  echo "Removed '$name'"
}

case "${1:-ls}" in
  ls)
    cmd_ls
    ;;
  add)
    shift
    cmd_add "$@"
    ;;
  rm)
    shift
    cmd_rm "$@"
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    echo "Unknown command: $1" >&2
    usage >&2
    exit 1
    ;;
esac

