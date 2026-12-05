#!/usr/bin/env python3
"""Provision a local database, initialize a release and render service files.

Deployment configuration is read as dotenv data, never executed as shell code.
This helper owns deployment state; application workflows remain in the backend.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
from pathlib import Path
from urllib.parse import unquote, urlparse
from uuid import uuid4

from dotenv import dotenv_values
import psycopg
from psycopg import sql
from psycopg.types.json import Jsonb


CATALOG_TABLES = (
    "roles", "model_providers", "model_types", "agents", "agent_teams", "tools", "skills",
)
# These fields hold paths or artifact metadata. Document/message body columns
# are intentionally absent: moving a server must preserve the author's prose.
MIGRATION_COLUMNS = {
    "zhiyan": {
        "tasks": ("input_json", "output_json", "trace_summary"),
        "task_events": ("payload",),
        "paper_reading_runs": ("source_metadata", "artifacts"),
        "patent_drafting_runs": ("source_metadata", "artifacts", "run_summary"),
        "academic_figure_runs": ("input_files", "artifacts", "dataset_summary", "figure_spec"),
        "project_artifacts": ("object_key", "metadata"),
        "personal_knowledge_papers": ("object_key", "metadata"),
        "users": ("avatar_object_key",),
    },
    "knowledge_base": {
        "papers": ("minio_pdf_key", "source_file", "pdf_path", "file_path", "object_key", "source_json"),
        "paper_fulltexts": ("minio_pdf_key", "file_path", "source_path", "metadata"),
        "upload_tasks": ("temp_key", "file_path", "source_path", "object_key"),
    },
}
PATH_KEYS = {
    "path", "file", "object_key", "avatar_object_key", "minio_pdf_key", "temp_key", "source_file", "source_files",
    "minio_pdf_key", "temp_key", "source_file", "data_files", "context_files", "sketch_files", "normalized_path", "output_dir",
    "source_path", "pdf_path", "file_path", "report_path", "markdown_path", "json_path",
}
PATH_CONTAINERS = {"artifacts", "figure_artifacts", "outputs", "output_files"}
DATA_DEFAULTS = {
    "AGENT_GENERATED_DIR": "backend/generated/literature_search",
    "INNOVATION_DATA_DIR": "backend/generated/ip",
    "PAPER_UPLOAD_DIR": "backend/uploads/papers",
    "PERSONAL_KB_UPLOAD_DIR": "backend/uploads/personal-knowledge",
    "CHAT_ATTACHMENT_DIR": "backend/uploads/chat-attachments",
    "COMPLIANCE_UPLOAD_DIR": "backend/uploads/compliance",
    "TRANSLATION_UPLOAD_DIR": "backend/uploads/translations",
    "PATENT_UPLOAD_DIR": "backend/uploads/patents",
    "PATENT_DRAFTING_DATA_DIR": "backend/generated/patent_drafting",
    "FIGURE_UPLOAD_DIR": "backend/uploads/figures",
    "ACADEMIC_FIGURE_DATA_DIR": "backend/generated/academic_figure",
    "ARXIV_DAILY_PDF_CACHE_DIR": "backend/generated/arxiv_daily_pdfs",
    "FORMULA_UPLOAD_DIR": "backend/uploads/formulas",
    "LITERATURE_PPT_UPLOAD_DIR": "backend/uploads/literature-ppt",
    "LITERATURE_PPT_DATA_DIR": "backend/generated/literature-ppt",
    "KB_DATA_DIR": "backend/knowledge_base_runtime/infrastructure/file-storage/data",
    "PAPER_READING_UV_CACHE_DIR": "state/uv-cache",
    "PLAYWRIGHT_BROWSERS_PATH": "state/ms-playwright",
}


def configuration(root: Path) -> tuple[dict, dict]:
    """Read persisted setup values without printing credentials."""
    env = dict(dotenv_values(root / "backend/.env"))
    bootstrap = root / "state/bootstrap.json"
    return env, json.loads(bootstrap.read_text()) if bootstrap.exists() else {}


def database_url(env: dict) -> str:
    value = env["DATABASE_URL"]
    return value.replace("postgresql+psycopg://", "postgresql://", 1)


def run_quiet(command: list[str], *, input_text: str | None = None, env: dict | None = None) -> None:
    """Run provisioning commands with credentials carried by stdin/environment."""
    result = subprocess.run(command, input=input_text, text=True, capture_output=True, env=env)
    if result.returncode:
        # PostgreSQL diagnostics can contain a password-bearing statement or
        # dump contents. Report the operation and exit code without echoing it.
        raise RuntimeError(f"{Path(command[0]).name} 执行失败（退出码 {result.returncode}），请检查数据库连接与权限")


def provision_db(root: Path) -> None:
    env, setup = configuration(root)
    uri = urlparse(database_url(env))
    if uri.hostname not in {"localhost", "127.0.0.1", "::1"}:
        raise RuntimeError("provision-db 用于本机 PostgreSQL，请先配置本地 DATABASE_URL")
    username, name = unquote(uri.username or "zhiyan"), unquote(uri.path.lstrip("/") or "zhiyan")
    password = setup.get("postgres_password") or unquote(uri.password or "")
    psql = ["sudo", "-u", "postgres", shutil.which("psql") or "psql", "-X", "-v", "ON_ERROR_STOP=1", "-d", "postgres", "-At"]
    # Existence queries and DDL use PostgreSQL identifiers/literals, including
    # generated passwords containing quotes, dollars or shell metacharacters.
    query = sql.SQL("SELECT EXISTS(SELECT 1 FROM pg_roles WHERE rolname={})").format(sql.Literal(username))
    result = subprocess.run(psql, input=query.as_string(), text=True, capture_output=True, check=True)
    action = "ALTER" if result.stdout.strip() == "t" else "CREATE"
    statement = sql.SQL("{} ROLE {} WITH LOGIN PASSWORD {};").format(
        sql.SQL(action), sql.Identifier(username), sql.Literal(password)
    )
    run_quiet(psql, input_text=statement.as_string())
    query = sql.SQL("SELECT EXISTS(SELECT 1 FROM pg_database WHERE datname={})").format(sql.Literal(name))
    result = subprocess.run(psql, input=query.as_string(), text=True, capture_output=True, check=True)
    if result.stdout.strip() != "t":
        statement = sql.SQL("CREATE DATABASE {} OWNER {} ENCODING 'UTF8' TEMPLATE template0;").format(
            sql.Identifier(name), sql.Identifier(username)
        )
        run_quiet(psql, input_text=statement.as_string())
    print("PostgreSQL 账户与数据库已就绪")


def postgres_environment(env: dict) -> dict:
    uri = urlparse(database_url(env))
    return {
        **os.environ,
        "PGHOST": uri.hostname or "localhost", "PGPORT": str(uri.port or 5432),
        "PGDATABASE": unquote(uri.path.lstrip("/")), "PGUSER": unquote(uri.username or ""),
        "PGPASSWORD": unquote(uri.password or ""),
    }


def database_has_tables(connection) -> bool:
    row = connection.execute(
        "SELECT EXISTS(SELECT 1 FROM information_schema.tables "
        "WHERE table_schema IN ('zhiyan','knowledge_base') AND table_type='BASE TABLE')"
    ).fetchone()
    return row[0]


def seed_catalog(connection, source: Path) -> None:
    """Install catalog definitions exported from the running service."""
    catalog = json.loads(source.read_text())
    for table in CATALOG_TABLES:
        columns = {
            name: kind for name, kind in connection.execute(
                "SELECT column_name,data_type FROM information_schema.columns "
                "WHERE table_schema='zhiyan' AND table_name=%s", (table,)
            )
        }
        for original in catalog.get(table, []):
            row = {key: value for key, value in original.items() if key in columns}
            for key in ("created_by", "owner_user_id", "reviewer_id"):
                if key in row:
                    row[key] = None
            values = [Jsonb(value) if columns[key] == "jsonb" and value is not None else value
                      for key, value in row.items()]
            statement = sql.SQL("INSERT INTO zhiyan.{} ({}) VALUES ({}) ON CONFLICT DO NOTHING").format(
                sql.Identifier(table), sql.SQL(",").join(map(sql.Identifier, row)),
                sql.SQL(",").join(sql.Placeholder() for _ in row),
            )
            connection.execute(statement, values)


def remap_path(value: str, replacements: tuple[tuple[str, str], ...]) -> str:
    for old, new in replacements:
        if value == old or value.startswith(old + "/"):
            return new + value[len(old):]
    return value


def remap_metadata(value, replacements, *, key: str = "", artifact: bool = False):
    """Rewrite recognized path values and count unrecognized path locations."""
    if isinstance(value, dict):
        result, unknown = {}, 0
        for child_key, child in value.items():
            result[child_key], count = remap_metadata(
                child, replacements, key=child_key,
                artifact=artifact or child_key in PATH_CONTAINERS,
            )
            unknown += count
        return result, unknown
    if isinstance(value, list):
        items, unknown = [], 0
        for child in value:
            updated, count = remap_metadata(child, replacements, key=key, artifact=artifact)
            items.append(updated)
            unknown += count
        return items, unknown
    if isinstance(value, str):
        changed = remap_path(value, replacements)
        if changed != value:
            if artifact or key in PATH_KEYS or key.endswith(("_path", "_dir")):
                return changed, 0
            return value, 1
    return value, 0


def relocate_database_paths(connection, root: Path) -> None:
    env, _ = configuration(root)
    replacements = (
        ("/www/wwwroot/zhiyan/backend/knowledge_base_runtime/infrastructure/file-storage/data", env.get("KB_DATA_DIR", str(root / "state/knowledge-base"))),
        ("/www/wwwroot/zhiyan-data/kb-texts", str(root / "state/kb-texts")),
        ("/www/wwwroot/zhiyan-data/milvus", str(root / "state/milvus")),
        ("/www/wwwroot/zhiyan-data", str(root / "state/legacy-data")),
        ("/www/wwwroot/zhiyan", str(root)),
        ("/opt/literature_ppt_tools", str(root / "backend/runtimes/literature-ppt")),
    )
    manifest = root / "migration/paths.json"
    if manifest.exists():
        manifest_data = json.loads(manifest.read_text())
        recorded = manifest_data["files"]
        dynamic = [(manifest_data["source_root"], str(root))]
        for entry in recorded:
            target = entry["target"]
            destination = str(root / target)
            if target == "state/knowledge-base":
                destination = env["KB_DATA_DIR"]
            elif target == "state/milvus":
                destination = str(Path(env["KB_MILVUS_URI"]).parent)
            dynamic.append((entry["source"], destination))
        replacements = tuple(sorted((*dynamic, *replacements), key=lambda pair: -len(pair[0])))
    changed = unknown = 0
    for schema, tables in MIGRATION_COLUMNS.items():
        for table, wanted in tables.items():
            columns = dict(connection.execute(
                "SELECT column_name,data_type FROM information_schema.columns "
                "WHERE table_schema=%s AND table_name=%s", (schema, table)
            ))
            for column in wanted:
                if column not in columns:
                    continue
                identifier = sql.Identifier(schema, table)
                field = sql.Identifier(column)
                statement = sql.SQL("SELECT ctid::text,{} FROM {} WHERE {}::text LIKE ANY(%s)").format(
                    field, identifier, field
                )
                patterns = ["%" + old + "%" for old, _new in replacements]
                for tid, value in connection.execute(statement, (patterns,)).fetchall():
                    updated, count = remap_metadata(value, replacements, key=column, artifact=column == "artifacts")
                    unknown += count
                    if updated != value:
                        adapted = Jsonb(updated) if columns[column] == "jsonb" else updated
                        connection.execute(sql.SQL("UPDATE {} SET {}=%s WHERE ctid::text=%s").format(
                            identifier, field
                        ), (adapted, tid))
                        changed += 1
    print(f"迁移路径：更新 {changed} 个字段；{unknown} 个未识别路径值保留原文")


def create_admin(connection, setup: dict) -> None:
    if not setup.get("admin_password"):
        return
    from werkzeug.security import generate_password_hash
    phone = str(setup.get("admin_phone") or "").replace(" ", "").replace("-", "")
    if len(phone) == 11 and phone.startswith("1"):
        phone = "+86" + phone
    if not phone or len(setup["admin_password"]) < 8:
        raise RuntimeError("初始化管理员需要手机号和至少 8 位密码")
    connection.execute(
        "INSERT INTO zhiyan.users (id,phone,password_hash,display_name,role_code,status,profile) "
        "VALUES (%s,%s,%s,%s,'system_admin','ACTIVE',%s) ON CONFLICT(phone) DO NOTHING",
        (uuid4(), phone, generate_password_hash(setup["admin_password"]),
         setup.get("admin_name", "Admin"), Jsonb({"organization": "未设置机构"})),
    )


def initialize(root: Path) -> None:
    env, setup = configuration(root)
    state = root / "state"
    state.mkdir(parents=True, exist_ok=True)
    dump, restored = root / "migration/database.dump", state / "database-restored"
    pg_env = postgres_environment(env)
    with psycopg.connect(database_url(env), autocommit=True) as connection:
        populated = database_has_tables(connection)
    if dump.exists() and not restored.exists():
        if populated:
            raise RuntimeError("目标库已有业务表；请为迁移包准备空数据库，再重新执行部署")
        # A single transaction leaves an empty target if restoring fails.
        run_quiet(["pg_restore", "--no-owner", "--no-privileges", "--exit-on-error",
                   "--single-transaction", "--dbname", pg_env["PGDATABASE"], str(dump)], env=pg_env)
        restored.write_text("restored\n")
    elif not populated:
        schema = root / "scripts/deploy/schema.sql"
        run_quiet(["psql", "-X", "-v", "ON_ERROR_STOP=1", "--single-transaction", "--file", str(schema)], env=pg_env)
    if not dump.exists():
        with psycopg.connect(database_url(env)) as connection:
            seed_catalog(connection, root / "scripts/deploy/catalog.json")
    with psycopg.connect(database_url(env)) as connection:
        if dump.exists():
            relocate_database_paths(connection, root)
        create_admin(connection, setup)
    # Credentials are already persisted as a password hash / DATABASE_URL.
    # Setup state can now be retained for reruns without keeping plaintexts.
    for key in ("admin_password", "postgres_password"):
        setup.pop(key, None)
    bootstrap = state / "bootstrap.json"
    bootstrap.write_text(json.dumps(setup, ensure_ascii=False, indent=2) + "\n")
    bootstrap.chmod(0o600)
    (state / "database-initialized").write_text("initialized\n")
    print("数据库初始化完成")


def render(root: Path) -> None:
    env, _ = configuration(root)
    state = root / "state"
    state.mkdir(parents=True, exist_ok=True)
    host = urlparse(env.get("PUBLIC_URL") or "http://localhost").hostname or "localhost"
    quoted_root = str(root).replace("\\", "\\\\").replace('"', '\\"').replace("%", "%%")
    service = f'''[Unit]
Description=Zhiyan research platform
After=network-online.target postgresql.service
Wants=network-online.target

[Service]
Type=simple
User=zhiyan
Group=zhiyan
WorkingDirectory="{quoted_root}/backend"
Environment="PATH={quoted_root}/.venv/bin:/usr/local/bin:/usr/bin:/bin"
ExecStart="{quoted_root}/.venv/bin/gunicorn" --workers 1 --worker-class gthread --threads 8 --timeout 3700 --graceful-timeout 60 --bind 127.0.0.1:5000 wsgi:app
Restart=on-failure
RestartSec=5
UMask=0027

[Install]
WantedBy=multi-user.target
'''
    nginx_root = str(root).replace("\\", "\\\\").replace('"', '\\"')
    nginx = f'''server {{
    listen 80 default_server;
    server_name {host};
    root "{nginx_root}/frontend/dist";
    index index.html;
    client_max_body_size 64m;
    location /api/ {{
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
        proxy_read_timeout 3700s;
        proxy_send_timeout 3700s;
    }}
    location / {{
        try_files $uri $uri/ /index.html;
    }}
}}
'''
    (state / "zhiyan.service").write_text(service)
    (state / "zhiyan.nginx").write_text(nginx)
    print("已生成 systemd 与 Nginx 配置")


def paths(root: Path) -> None:
    env, _ = configuration(root)
    result = {root / "state", root / "state/legacy-data"}
    for key, default in DATA_DEFAULTS.items():
        path = Path(env.get(key) or str(root / default))
        result.add(path if path.is_absolute() else root / "backend" / path)
    uri = env.get("KB_MILVUS_URI", "")
    if uri and "://" not in uri:
        result.add(Path(uri).parent)
    for path in sorted(result):
        print(path)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, required=True)
    parser.add_argument("command", choices=("provision-db", "initialize", "render", "paths"))
    args = parser.parse_args()
    actions = {"provision-db": provision_db, "initialize": initialize, "render": render, "paths": paths}
    actions[args.command](args.root.resolve())


if __name__ == "__main__":
    main()
