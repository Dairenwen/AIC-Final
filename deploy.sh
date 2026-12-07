#!/usr/bin/env bash
# Installation collects settings once; service commands reuse the saved configuration.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ACTION=${1:-run}
case "$ACTION" in
  run) exec bash "$ROOT/scripts/deploy/install.sh" --start-if-installed ;;
  install) exec bash "$ROOT/scripts/deploy/install.sh" ;;
  configure) exec sudo python3 "$ROOT/scripts/deploy/configure.py" --root "$ROOT" --configure ;;
  start|stop|restart|status) exec sudo systemctl "$ACTION" zhiyan.service ;;
  logs) exec sudo journalctl -u zhiyan.service -f ;;
  doctor) exec sudo "$ROOT/.venv/bin/python" "$ROOT/scripts/deploy/doctor.py" --root "$ROOT" ;;
  export) shift; exec sudo "$ROOT/.venv/bin/python" "$ROOT/scripts/deploy/export_migration.py" --root "$ROOT" "$@" ;;
  *) echo '用法：./deploy.sh run|install|configure|start|stop|restart|status|logs|doctor|export'; exit 2 ;;
esac
