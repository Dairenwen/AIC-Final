#!/usr/bin/env python3
"""Build a source release with prebuilt frontend and an optional encrypted migration."""
from __future__ import annotations
import argparse
import hashlib
import io
import json
from pathlib import Path
import subprocess
import tarfile


def build(root: Path, output: Path, migration: Path | None = None):
    files = subprocess.check_output(['git', 'ls-files', '-z'], cwd=root).decode().split('\0')
    files = [name for name in files if name and (name.split('/')[0] in
             {'backend', 'frontend', 'scripts', 'docs'} or name in
             {'README.md', 'LICENSE', '.gitignore', '.gitattributes', 'docker-compose.yml', 'deploy.sh'})]
    files = [name for name in files if Path(name).name == '.env.example' or not Path(name).name.startswith('.env')]
    # Generated data, credentials and workstation dependencies are never input.
    files = [name for name in files if not any(part in {'node_modules', '.venv', '__pycache__', 'generated', 'uploads'} for part in Path(name).parts)]
    dist = root / 'frontend/dist'
    if not (dist / 'index.html').is_file():
        raise RuntimeError('请先构建 frontend/dist，再生成发布包')
    files.extend(str(p.relative_to(root)) for p in dist.rglob('*') if p.is_file() and '.well-known' not in p.parts)
    manifest = {'source_commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=root).decode().strip(), 'files': {}}
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open('xb') as stream, tarfile.open(fileobj=stream, mode='w:gz') as archive:
        for name in sorted(set(files)):
            path = root / name
            if not path.is_file():
                raise RuntimeError('发布文件缺失：' + name)
            data = path.read_bytes()
            manifest['files'][name] = hashlib.sha256(data).hexdigest()
            info = tarfile.TarInfo('zhiyan/' + name)
            info.size, info.mode = len(data), 0o755 if name.endswith('.sh') else 0o644
            archive.addfile(info, io.BytesIO(data))
        if migration:
            archive.add(migration, arcname='zhiyan/migration.tar.gz.enc', recursive=False)
            manifest['files']['migration.tar.gz.enc'] = hashlib.sha256(migration.read_bytes()).hexdigest()
        data = json.dumps(manifest, ensure_ascii=False, indent=2).encode()
        info = tarfile.TarInfo('zhiyan/RELEASE-MANIFEST.json')
        info.size, info.mode = len(data), 0o644
        archive.addfile(info, io.BytesIO(data))
    digest = hashlib.sha256(output.read_bytes()).hexdigest()
    output.with_name(output.name + '.sha256').write_text(digest + '  ' + output.name + '\n')
    print(f'发布包：{output}（{output.stat().st_size / 1024 / 1024:.1f} MB）')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--migration', type=Path, help='已加密的配置或完整迁移包')
    args = parser.parse_args()
    build(args.root.resolve(), args.output.resolve(), args.migration)
