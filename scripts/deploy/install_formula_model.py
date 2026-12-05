#!/usr/bin/env python3
"""Fetch the same model assets verified on the server, with atomic completion."""
import argparse
import hashlib
import json
from pathlib import Path
import os
import requests


def digest(path):
    value = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            value.update(block)
    return value.hexdigest()


def install(root):
    manifest = json.loads((root / 'scripts/deploy/formula-model-sha256.json').read_text())
    directory = root / 'backend/app/tools/formula_recognition/runtime/unimernet/models/unimernet_base'
    directory.mkdir(parents=True, exist_ok=True)
    for name, expected in manifest.items():
        destination = directory / name
        if destination.is_file() and digest(destination) == expected:
            continue
        print('下载公式模型文件：' + name, flush=True)
        partial = destination.with_suffix(destination.suffix + '.part')
        url = 'https://huggingface.co/wanderkid/unimernet_base/resolve/main/' + name
        with requests.get(url, stream=True, timeout=(20, 300)) as response:
            response.raise_for_status()
            with partial.open('wb') as stream:
                for block in response.iter_content(1024 * 1024):
                    stream.write(block)
        if digest(partial) != expected:
            raise RuntimeError('公式模型校验值与已核对版本不同：' + name)
        os.replace(partial, destination)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, required=True)
    install(parser.parse_args().root.resolve())
