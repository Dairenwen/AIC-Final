"""Keep normal regression tests independent of a running knowledge database."""
import os

import pytest


# Live knowledge checks are opt-in; ordinary tests mock their database access.
os.environ.setdefault("KNOWLEDGE_BASE_EMBEDDED", "false")


def pytest_addoption(parser):
    parser.addoption("--live-knowledge-base", action="store_true",
                     help="Run integration checks against the configured knowledge database")


def pytest_collection_modifyitems(config, items):
    if config.getoption("--live-knowledge-base"):
        return
    skip = pytest.mark.skip(reason="Requires --live-knowledge-base and a configured knowledge database")
    for item in items:
        if "live_knowledge_base" in item.keywords:
            item.add_marker(skip)
