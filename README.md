## default

```
$ nix run .#default -- --help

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

```

## cronctl

```
$ nix run .#cronctl -- --help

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

```

