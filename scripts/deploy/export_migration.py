#!/usr/bin/env python3
"""Export an encrypted PostgreSQL and runtime-file migration snapshot."""
from __future__ import annotations

import argparse
import base64
import getpass
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
from datetime import UTC, datetime
from urllib.parse import unquote, urlparse


def migration_environment(values: dict[str, str | None]) -> dict[str, str]:
    """Make the application's existing encryption key explicit for migration."""
    result = {key: str(value or "") for key, value in values.items()}
    result.setdefault("SECRET_KEY", "dev-only-change-me")
    if not result.get("MODEL_CONFIG_ENCRYPTION_KEY", "").strip():
        derived = hashlib.sha256(f"zhiyan-model-config:{result['SECRET_KEY']}".encode()).digest()
        result["MODEL_CONFIG_ENCRYPTION_KEY"] = base64.urlsafe_b64encode(derived).decode()
    return result


def environment_bytes(values: dict[str, str]) -> bytes:
    lines = []
    for key, value in values.items():
        escaped = value.replace("\\", "\\\\").replace("'", "\\'")
        lines.append(f"{key}='{escaped}'\n")
    return "".join(lines).encode("utf-8")


def migration_sources(root: Path, values: dict[str, str]) -> list[tuple[Path, str]]:
    """Map production data into stable paths inside the new installation."""
    backend = root / "backend"
    kb_root = Path(values.get("KNOWLEDGE_BASE_ROOT") or "knowledge_base_runtime")
    if not kb_root.is_absolute():
        kb_root = backend / kb_root
    kb_data = Path(values.get("KB_DATA_DIR") or kb_root / "infrastructure/file-storage/data")
    if not kb_data.is_absolute():
        kb_data = kb_root / kb_data
    sources = [(backend / "uploads", "backend/uploads"), (backend / "generated", "backend/generated"),
               (kb_data, "state/knowledge-base"), (root.parent / "zhiyan-data/kb-texts", "state/kb-texts")]
    milvus_uri = values.get("KB_MILVUS_URI", "")
    if milvus_uri and "://" not in milvus_uri:
        store = Path(milvus_uri)
        if not store.is_absolute():
            store = backend / store
        # The SQLite file and its WAL/sidecar files belong to one snapshot.
        sources.append((store.parent, "state/milvus"))
    return [(source.resolve(), target) for source, target in sources if source.exists()]


def file_inventory(sources: list[tuple[Path, str]]) -> dict[str, tuple]:
    """Record names and file metadata so a changing online store is rejected."""
    inventory: dict[str, tuple] = {}
    for source, _target in sources:
        paths = [source]
        if source.is_dir():
            for directory, names, files in os.walk(source, followlinks=False):
                paths.extend(Path(directory) / name for name in sorted(names + files))
        for path in paths:
            info = path.lstat()
            inventory[str(path)] = (info.st_ino, info.st_mode, info.st_size, info.st_mtime_ns)
    return inventory


def assert_idle(dsn: str, values: dict[str, str]) -> None:
    import psycopg
    from psycopg import sql

    schema = values.get("KB_DB_SCHEMA", "knowledge_base")
    tables = [("zhiyan", "tasks", ("QUEUED", "RUNNING")), *[
        (schema, name, ("QUEUED", "RUNNING", "PENDING", "PROCESSING", "INDEXING", "STARTED"))
        for name in ("upload_tasks", "agent_jobs", "qa_generation_runs", "dpo_generation_runs")
    ]]
    with psycopg.connect(dsn) as connection:
        for namespace, name, statuses in tables:
            exists = connection.execute("SELECT to_regclass(%s)", (f"{namespace}.{name}",)).fetchone()[0]
            if exists is None:
                continue
            query = sql.SQL("SELECT count(*) FROM {}.{} WHERE upper(status) = ANY(%s)").format(sql.Identifier(namespace), sql.Identifier(name))
            count = connection.execute(query, (list(statuses),)).fetchone()[0]
            if count:
                raise RuntimeError(f"{namespace}.{name} 存在 {count} 个执行中任务，请等待其完成后重新导出")
        exists = connection.execute("SELECT to_regclass('zhiyan.personal_knowledge_papers')").fetchone()[0]
        if exists:
            count = connection.execute("SELECT count(*) FROM zhiyan.personal_knowledge_papers WHERE metadata->>'index_status' = 'INDEXING'").fetchone()[0]
            if count:
                raise RuntimeError(f"个人知识库存在 {count} 个入库任务，请等待其完成后重新导出")


def postgres_environment(database_url: str) -> dict[str, str]:
    parsed = urlparse(database_url.replace("postgresql+psycopg://", "postgresql://"))
    return {**os.environ, "PGHOST": parsed.hostname or "127.0.0.1", "PGPORT": str(parsed.port or 5432),
            "PGUSER": unquote(parsed.username or ""), "PGPASSWORD": unquote(parsed.password or ""),
            "PGDATABASE": unquote(parsed.path.lstrip("/"))}


def add_bytes(archive: tarfile.TarFile, name: str, data: bytes) -> None:
    member = tarfile.TarInfo(name)
    member.size = len(data)
    member.mode = 0o600
    archive.addfile(member, io.BytesIO(data))


def export_snapshot(root: Path, output: Path, values: dict[str, str], password: bytes, pg_bin: Path | None = None) -> dict:
    import psycopg

    dsn = values["DATABASE_URL"].replace("postgresql+psycopg://", "postgresql://")
    assert_idle(dsn, values)
    sources = migration_sources(root, values)
    before = file_inventory(sources)
    manifest = {"created_at": datetime.now(UTC).isoformat(), "source_root": str(root),
                "database": "database.dump", "files": [{"source": str(p), "target": target} for p, target in sources],
                "consistency": "PostgreSQL MVCC snapshot; runtime filenames and stat metadata unchanged throughout export"}
    descriptor, dump_name = tempfile.mkstemp(prefix="zhiyan-database-", suffix=".dump", dir=output.parent)
    os.close(descriptor)
    dump = Path(dump_name)
    partial = output.with_name(output.name + ".partial")
    process = None
    try:
        pg_dump = str(pg_bin / "pg_dump") if pg_bin else shutil.which("pg_dump")
        if not pg_dump:
            raise RuntimeError("请安装 PostgreSQL 客户端或通过 --pg-bin 指定 pg_dump 所在目录")
        # Keep the exported transaction open until pg_dump has consumed it.
        with psycopg.connect(dsn) as connection:
            connection.execute("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ, READ ONLY")
            snapshot = connection.execute("SELECT pg_export_snapshot()").fetchone()[0]
            subprocess.run([pg_dump, "-Fc", "--no-owner", "--no-privileges", "--snapshot", snapshot, "--file", str(dump)],
                           env=postgres_environment(values["DATABASE_URL"]), check=True)
        read_fd, write_fd = os.pipe()
        try:
            # The passphrase travels through an inherited descriptor, not argv.
            with partial.open("xb") as encrypted:
                partial.chmod(0o600)
                process = subprocess.Popen(["openssl", "enc", "-aes-256-cbc", "-salt", "-pbkdf2", "-iter", "200000", "-md", "sha256", "-pass", f"fd:{read_fd}"],
                                           stdin=subprocess.PIPE, stdout=encrypted, pass_fds=(read_fd,))
                os.close(read_fd)
                read_fd = -1
                os.write(write_fd, password + b"\n")
                os.close(write_fd)
                write_fd = -1
                with tarfile.open(fileobj=process.stdin, mode="w|gz") as archive:
                    add_bytes(archive, "migration/private/backend.env", environment_bytes(values))
                    add_bytes(archive, "migration/paths.json", json.dumps(manifest, ensure_ascii=False, indent=2).encode())
                    archive.add(dump, arcname="migration/database.dump", recursive=False)
                    for source, target in sources:
                        archive.add(source, arcname=f"migration/files/{target}", recursive=False)
                        if source.is_dir():
                            for path_string in sorted(before):
                                path = Path(path_string)
                                if path != source and path.is_relative_to(source):
                                    archive.add(path, arcname=f"migration/files/{target}/{path.relative_to(source).as_posix()}", recursive=False)
                process.stdin.close()
                if process.wait() != 0:
                    raise RuntimeError("OpenSSL 加密导出失败")
        finally:
            if read_fd >= 0:
                os.close(read_fd)
            if write_fd >= 0:
                os.close(write_fd)
        assert_idle(dsn, values)
        if before != file_inventory(sources):
            raise RuntimeError("导出期间运行文件发生变化，请在入库和上传任务完成后重新导出")
        partial.rename(output)
        return manifest
    finally:
        if process and process.poll() is None:
            process.terminate()
            process.wait()
        # This is the one temporary dump created by this invocation.
        dump.unlink()


def main() -> None:
    from dotenv import dotenv_values

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--pg-bin", type=Path, help="pg_dump 所在目录")
    parser.add_argument("--password-file", type=Path, help="权限为 0600 的加密口令文件")
    args = parser.parse_args()
    root, output = args.root.resolve(), args.output.resolve()
    if not str(output).endswith(".tar.gz.enc"):
        parser.error("输出文件名须以 .tar.gz.enc 结尾")
    if output.exists() or output.with_name(output.name + ".partial").exists():
        parser.error("此输出路径已存在，请选择新的明确路径")
    output.parent.mkdir(parents=True, exist_ok=True)
    if args.password_file:
        if args.password_file.stat().st_mode & 0o077:
            parser.error("加密口令文件权限须为 0600")
        password = args.password_file.read_bytes().rstrip(b"\r\n")
    else:
        password = getpass.getpass("迁移包加密口令：").encode()
        if password != getpass.getpass("再次输入加密口令：").encode():
            parser.error("两次口令不一致")
    if not password or b"\n" in password:
        parser.error("请填写单行加密口令")
    env = root / "backend/.env"
    if not env.is_file():
        parser.error("请在已有 backend/.env 的项目服务器上执行导出")
    values = migration_environment(dict(dotenv_values(env)))
    try:
        manifest = export_snapshot(root, output, values, password, args.pg_bin)
    except (RuntimeError, subprocess.CalledProcessError, OSError) as exc:
        parser.exit(1, f"导出未完成：{type(exc).__name__}: {exc}\n请检查同名 .partial 文件，并使用新文件名重试。\n")
    print(f"已导出加密迁移包：{output}（{len(manifest['files'])} 类运行数据）")
    print("数据库使用 MVCC 快照；导出期间运行文件元数据已核对一致。")


if __name__ == "__main__":
    main()
