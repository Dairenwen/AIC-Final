#!/usr/bin/env python3
"""Verify installation prerequisites and the running API without creating tasks."""
from __future__ import annotations
import argparse
import json
import time
from pathlib import Path
from urllib.request import urlopen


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
    deadline = time.monotonic() + args.wait
    while True:
        try:
            with urlopen('http://127.0.0.1:5000/api/v1/health/ready', timeout=15) as response:
                data = json.load(response)['data']
            checks['数据库'] = data['components']['database'] == 'up'
            for name, status in data['agents'].items():
                checks['Agent:' + name] = status['readiness'] == 'READY'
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
