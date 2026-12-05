#!/usr/bin/env bash
# Ubuntu 24.04 x86_64 installation, using CPU inference and one application worker.
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
if [[ $EUID != 0 ]]; then exec sudo bash "$0" "$@"; fi
# A completed installation starts directly; API settings stay in backend/.env.
if [[ ${1:-} == --start-if-installed && -f "$ROOT/state/install-complete" ]]; then
  exec systemctl start zhiyan.service
fi
source /etc/os-release
[[ $ID == ubuntu && $VERSION_ID == 24.04 && $(uname -m) == x86_64 ]] || {
  echo '此安装脚本适用于 Ubuntu 24.04 x86_64。'; exit 1;
}
# Standard paths keep service configuration and external runtimes portable.
[[ $ROOT != *' '* && $ROOT != *$'\n'* ]] || { echo '请克隆到 /opt/zhiyan 这样的路径。'; exit 1; }
export DEBIAN_FRONTEND=noninteractive
# Wheels are installed into their runtime environments instead of a second
# download cache. uv's executable environment cache is retained separately.
export PIP_NO_CACHE_DIR=1
export PIP_DISABLE_PIP_VERSION_CHECK=1
apt-get update
apt-get install -y ca-certificates curl gnupg openssl xz-utils python3.12-venv python3.12-dev \
  build-essential pkg-config libpq-dev nginx fonts-noto-cjk fontconfig libgl1 libglib2.0-0 \
  imagemagick libmagickwand-dev poppler-utils certbot python3-certbot-nginx

# PostgreSQL 18 matches the exported schema/dump format of the original service.
if ! command -v /usr/lib/postgresql/18/bin/pg_restore >/dev/null; then
  install -d /usr/share/postgresql-common/pgdg
  curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc
  echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt $VERSION_CODENAME-pgdg main" > /etc/apt/sources.list.d/zhiyan-pgdg.list
  apt-get update
  apt-get install -y postgresql-18 postgresql-client-18
fi
export PATH="/usr/lib/postgresql/18/bin:$PATH"
systemctl enable --now postgresql
id zhiyan >/dev/null 2>&1 || useradd --system --user-group --home-dir "$ROOT/state" --shell /usr/sbin/nologin zhiyan
install -d -m 700 "$ROOT/state"

# An encrypted migration archive is optional. A second install reuses its state.
if [[ -f "$ROOT/migration.tar.gz.enc" && ! -f "$ROOT/state/migration-extracted" ]]; then
  read -rsp '迁移压缩包解密口令：' MIGRATION_PASSWORD; echo
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 \
    -in "$ROOT/migration.tar.gz.enc" -pass fd:3 3<<<"$MIGRATION_PASSWORD" | tar -xzf - -C "$ROOT"
  unset MIGRATION_PASSWORD
  touch "$ROOT/state/migration-extracted"
fi
python3 "$ROOT/scripts/deploy/configure.py" --root "$ROOT"
python3.12 -m venv "$ROOT/.venv"
PYTHON="$ROOT/.venv/bin/python"
"$PYTHON" -m pip install --upgrade pip wheel setuptools
# Milvus may import tensor utilities; the CPU wheel prevents CUDA downloads.
"$PYTHON" -m pip install torch==2.14.0 torchvision==0.29.0 --index-url https://download.pytorch.org/whl/cpu
"$PYTHON" -m pip install -r "$ROOT/scripts/deploy/requirements-production.txt"

# Restore uploaded files and generated artifacts before relocating database paths.
"$PYTHON" "$ROOT/scripts/deploy/restore_files.py" --root "$ROOT"
"$PYTHON" "$ROOT/scripts/deploy/bootstrap.py" --root "$ROOT" provision-db
"$PYTHON" "$ROOT/scripts/deploy/bootstrap.py" --root "$ROOT" initialize
"$PYTHON" "$ROOT/scripts/deploy/bootstrap.py" --root "$ROOT" paths | while IFS= read -r directory; do
  install -d -o zhiyan -g zhiyan "$directory"
done
chown -R zhiyan:zhiyan "$ROOT/backend" "$ROOT/.venv" "$ROOT/state"
chmod 755 "$ROOT" "$ROOT/frontend"
# Install browser binaries as the same user who executes patent searches.
"$PYTHON" -m playwright install-deps chromium
sudo -u zhiyan env PLAYWRIGHT_BROWSERS_PATH="$ROOT/state/ms-playwright" "$PYTHON" -m playwright install chromium
sudo -u zhiyan env UV_CACHE_DIR="$ROOT/state/uv-cache" "$ROOT/.venv/bin/uv" run --no-project \
  --with 'httpx[socks]>=0.28,<1' --with 'jsonschema>=4.23,<5' --with 'langgraph>=0.6,<2' \
  --with 'pydantic>=2.10,<3' --with 'pypdf>=5.7,<7' --with 'pymupdf>=1.26,<2' \
  --no-managed-python --python /usr/bin/python3.12 python -c 'import httpx,jsonschema,langgraph,pydantic,pypdf,pymupdf; print("论文精读依赖已就绪")'

# Formula recognition keeps its own NumPy/Transformers versions.
FORMULA="$ROOT/backend/app/tools/formula_recognition/runtime"
python3.12 -m venv "$FORMULA/.venv"
"$FORMULA/.venv/bin/python" -m pip install --upgrade pip wheel 'setuptools<81'
"$FORMULA/.venv/bin/python" -m pip install torch==2.14.0 torchvision==0.29.0 --index-url https://download.pytorch.org/whl/cpu
"$FORMULA/.venv/bin/python" -m pip install -r "$FORMULA/requirements-inference.txt"
"$FORMULA/.venv/bin/python" -m pip install --no-deps -e "$FORMULA/unimernet"
"$FORMULA/.venv/bin/python" "$ROOT/scripts/deploy/install_formula_model.py" --root "$ROOT"
chown -R zhiyan:zhiyan "$FORMULA"

# Build the frontend from the checkout on an explicit installation/update.
# Reuse the small Node toolchain, then remove its one downloaded archive.
NODE_VERSION=22.17.1
NODE_ARCHIVE="node-v$NODE_VERSION-linux-x64.tar.xz"
if [[ ! -x "$ROOT/state/node-v$NODE_VERSION-linux-x64/bin/node" ]]; then
  curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/$NODE_ARCHIVE" -o "$ROOT/state/$NODE_ARCHIVE"
  curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/SHASUMS256.txt" -o "$ROOT/state/node-SHASUMS256.txt"
  (cd "$ROOT/state" && grep " $NODE_ARCHIVE\$" node-SHASUMS256.txt | sha256sum --check -)
  tar -xJf "$ROOT/state/$NODE_ARCHIVE" -C "$ROOT/state"
  unlink "$ROOT/state/$NODE_ARCHIVE"
fi
export PATH="$ROOT/state/node-v$NODE_VERSION-linux-x64/bin:$PATH"
(cd "$ROOT/frontend" && npm ci --no-audit --no-fund && npm run build)
chmod -R a+rX "$ROOT/frontend/dist"
"$PYTHON" "$ROOT/scripts/deploy/bootstrap.py" --root "$ROOT" render
install -m 644 "$ROOT/state/zhiyan.service" /etc/systemd/system/zhiyan.service
install -m 644 "$ROOT/state/zhiyan.nginx" /etc/nginx/sites-available/zhiyan
ln -sfn /etc/nginx/sites-available/zhiyan /etc/nginx/sites-enabled/zhiyan
# Ubuntu's welcome site is one known symlink; remove that single entry.
if [[ -L /etc/nginx/sites-enabled/default && $(readlink -f /etc/nginx/sites-enabled/default) == /etc/nginx/sites-available/default ]]; then
  unlink /etc/nginx/sites-enabled/default
fi
nginx -t
systemctl daemon-reload
systemctl enable zhiyan.service
systemctl restart zhiyan.service
systemctl reload nginx
PUBLIC_URL=$("$PYTHON" -c 'import sys; from dotenv import dotenv_values; print(dotenv_values(sys.argv[1])["PUBLIC_URL"])' "$ROOT/backend/.env")
if [[ $PUBLIC_URL == https://* ]]; then
  HOST=${PUBLIC_URL#https://}
  certbot --nginx -d "$HOST" --non-interactive --agree-tos --register-unsafely-without-email --redirect
fi
"$PYTHON" "$ROOT/scripts/deploy/doctor.py" --root "$ROOT" --wait 90
date -u +%FT%TZ > "$ROOT/state/install-complete"
printf '部署完成：%s\n后续启动：./deploy.sh start\n' "$PUBLIC_URL"
