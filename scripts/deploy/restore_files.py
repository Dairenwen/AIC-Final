#!/usr/bin/env python3
"""Restore a migration file tree into the paths configured for this server."""
from __future__ import annotations
import argparse
import json
import shutil
from pathlib import Path
from dotenv import dotenv_values


def restore(root: Path):
    marker = root / 'state/files-restored'
    manifest = root / 'migration/paths.json'
    if marker.exists() or not manifest.exists():
        return
    env = dotenv_values(root / 'backend/.env')
    # Only archives created by export_migration.py supply this manifest.
    manifest_data = json.loads(manifest.read_text())
    for entry in manifest_data['files']:
        target = entry['target']
        source = root / 'migration/files' / target
        # Stable export categories are mapped to the new configuration.
        if target == 'state/knowledge-base':
            destination = Path(env['KB_DATA_DIR'])
        elif target == 'state/milvus':
            destination = Path(env['KB_MILVUS_URI']).parent
        else:
            destination = root / target
        if source.is_dir():
            shutil.copytree(source, destination, dirs_exist_ok=True)
        elif source.is_file():
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, destination)
        print('已恢复：' + target)
    marker.parent.mkdir(parents=True, exist_ok=True)
    marker.write_text('restored\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, required=True)
    restore(parser.parse_args().root.resolve())
