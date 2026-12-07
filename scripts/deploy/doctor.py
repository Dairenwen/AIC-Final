#!/usr/bin/env python3
"""Verify installation prerequisites and the running API without creating tasks."""
from __future__ import annotations
import argparse
import json
import os
import subprocess
import time
from pathlib import Path
from urllib.request import urlopen

from dotenv import dotenv_values


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, required=True)
    parser.add_argument('--wait', type=int, default=5)
    args = parser.parse_args()
    root = args.root.resolve()
    checks = {}
    for name, path in {
        '配置': root / 'backend/.env', '前端': root / 'frontend/dist/index.html',
        '论文精读': root / 'backend/app/agents/paper_reading/runtime/scripts/run_real_pdf_agent.py',
        'PPT解析': root / 'backend/runtimes/literature-ppt/document_parser.py',
        'PPT生成': root / 'backend/runtimes/literature-ppt/ppt_builder.py',
        '公式模型': root / 'backend/app/tools/formula_recognition/runtime/unimernet/models/unimernet_base/pytorch_model.pth',
    }.items():
        checks[name] = path.is_file()
    # Probe the configured child interpreter: checking source files alone does
    # not detect a venv symlink being replaced by the system Python executable.
    env = dotenv_values(root / 'backend/.env')
    python = env.get('LITERATURE_PPT_PYTHON') or str(root / '.venv/bin/python')
    try:
        result = subprocess.run([python, '-c', 'import fitz, pptx'],
                                capture_output=True, timeout=30)
        checks['PPT运行依赖'] = result.returncode == 0
    except (OSError, subprocess.TimeoutExpired):
        checks['PPT运行依赖'] = False
    # Exercise the real reading entry point and headless browser. Both can be
    # missing dependencies while their source directories still exist.
    runtime_env = {**os.environ, **{key: value for key, value in env.items() if value is not None}}
    commands = {
        '精读运行依赖': [str(root / '.venv/bin/python'), str(root / 'backend/app/agents/paper_reading/runtime/scripts/run_real_pdf_agent.py'), '--help'],
        '专利检索浏览器': [str(root / '.venv/bin/python'), '-c',
                        'from playwright.sync_api import sync_playwright; '
                        'p=sync_playwright().start(); b=p.chromium.launch(headless=True); b.close(); p.stop()'],
    }
    for name, command in commands.items():
        try:
            result = subprocess.run(command, capture_output=True, env=runtime_env, timeout=30)
            checks[name] = result.returncode == 0
        except (OSError, subprocess.TimeoutExpired):
            checks[name] = False
    deadline = time.monotonic() + args.wait
    while True:
        try:
            with urlopen('http://127.0.0.1:5000/api/v1/health/ready', timeout=15) as response:
                data = json.load(response)['data']
            checks['数据库'] = data['components']['database'] == 'up'
            for name, status in data['agents'].items():
                checks['Agent:' + name] = status['readiness'] == 'READY'
            checks['API服务'] = data['status'] == 'ready'
            if checks['API服务'] or time.monotonic() >= deadline:
                break
        except (OSError, ValueError, KeyError):
            if time.monotonic() >= deadline:
                checks['API服务'] = False
                break
        time.sleep(1)
    for name, ready in checks.items():
        print(('通过' if ready else '待处理') + '：' + name)
    raise SystemExit(0 if all(checks.values()) else 1)


if __name__ == '__main__':
    main()
