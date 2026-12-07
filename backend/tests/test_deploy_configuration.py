"""Normal first-install and restart checks for the deployment wizard."""
from __future__ import annotations

import importlib.util
import json
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[2] / "scripts/deploy/configure.py"
spec = importlib.util.spec_from_file_location("deployment_configuration", SCRIPT)
configure = importlib.util.module_from_spec(spec)
spec.loader.exec_module(configure)


class ConfigurationTest(unittest.TestCase):
    def test_fresh_checkout_contains_database_initialization_assets(self):
        root = SCRIPT.parents[2]
        schema = (root / "scripts/deploy/schema.sql").read_text()
        catalog = json.loads((root / "scripts/deploy/catalog.json").read_text())
        self.assertIn("CREATE SCHEMA zhiyan", schema)
        self.assertIn("CREATE SCHEMA knowledge_base", schema)
        self.assertEqual(len(catalog["agents"]), 11)
        self.assertEqual(len(catalog["tools"]), 5)

    def test_first_install_collects_api_keys_and_generates_private_configuration(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "backend").mkdir()
            (root / "backend/.env.example").write_text("USER_API_MODEL_NAME=chat-model\n")

            def answer(label):
                return "https://research.example" if label.startswith("访问地址") else ""

            def secret(label):
                if label.startswith("默认对话"):
                    return "chat-secret"
                if label.startswith("向量嵌入"):
                    return "embedding-secret"
                if label.startswith("初始管理员"):
                    return "admin-password"
                return ""

            values, bootstrap = configure.collect_config(root, {}, input_fn=answer, secret_fn=secret)
            path = root / "backend/.env"
            configure.write_env(path, values)
            saved = configure.load_env(path)
            self.assertEqual(saved, values)
            self.assertEqual(stat.S_IMODE(path.stat().st_mode), 0o600)
            self.assertEqual(saved["USER_API_MODEL_API_KEY"], "chat-secret")
            self.assertEqual(saved["QWEN_DPO_API_KEY"], "chat-secret")
            self.assertEqual(saved["KB_RERANKER_API_KEY"], "embedding-secret")
            self.assertEqual(saved["AUTH_COOKIE_SECURE"], "true")
            self.assertEqual(saved["KB_DATA_DIR"], str(root / "state/knowledge-base"))
            self.assertEqual(saved["AGENT_GENERATED_DIR"], str(root / "backend/generated/literature_search"))
            self.assertEqual(saved["FORMULA_RECOGNITION_DEVICE"], "cpu")
            self.assertEqual(bootstrap["admin_password"], "admin-password")
            self.assertEqual(len(configure.base64.urlsafe_b64decode(saved["MODEL_CONFIG_ENCRYPTION_KEY"])), 32)

    def test_migration_retains_encryption_credentials_and_moves_storage_paths(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            existing = {
                "PUBLIC_URL": "http://old.example",
                "USER_API_MODEL_BASE_URL": "https://chat.example/v1",
                "USER_API_MODEL_NAME": "private-model",
                "USER_API_MODEL_API_KEY": "chat-secret",
                "QWEN_DPO_BASE_URL": "https://platform.example/v1",
                "QWEN_DPO_MODEL": "fine-tuned-model",
                "QWEN_DPO_API_KEY": "platform-secret",
                "KB_EMBEDDING_API_KEY": "embedding-secret",
                "KB_RERANKER_API_KEY": "rerank-secret",
                "MODEL_CONFIG_ENCRYPTION_KEY": "existing-encryption-key",
                "SECRET_KEY": "existing-session-secret",
                "DATABASE_URL": "postgresql+psycopg://old:db-secret@oldhost:5432/old",
                "KB_DATA_DIR": "/old/storage",
                "CHAT_ATTACHMENT_DIR": "/old/chat-attachments",
            }
            values, bootstrap = configure.collect_config(
                root, existing,
                input_fn=lambda label: "https://new.example" if label.startswith("访问地址") else "",
                secret_fn=lambda _: "",
            )
            for key in ("MODEL_CONFIG_ENCRYPTION_KEY", "SECRET_KEY", "USER_API_MODEL_API_KEY", "QWEN_DPO_API_KEY", "KB_EMBEDDING_API_KEY", "KB_RERANKER_API_KEY"):
                self.assertEqual(values[key], existing[key])
            self.assertEqual(values["QWEN_DPO_MODEL"], "fine-tuned-model")
            self.assertIn("@127.0.0.1:5432/zhiyan", values["DATABASE_URL"])
            self.assertEqual(bootstrap["postgres_password"], "db-secret")
            self.assertNotIn("admin_password", bootstrap)
            self.assertEqual(values["KB_DATA_DIR"], str(root / "state/knowledge-base"))
            self.assertEqual(values["CHAT_ATTACHMENT_DIR"], str(root / "backend/uploads/chat-attachments"))

    def test_restart_uses_saved_configuration_without_a_terminal(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            path = root / "backend/.env"
            configure.write_env(path, {"SECRET_KEY": "kept", "VALUE": "key's \\ value # preserved"})
            before = path.read_bytes()
            result = subprocess.run([sys.executable, str(SCRIPT), "--root", str(root)], input="", text=True, capture_output=True)
            self.assertEqual(result.returncode, 0)
            self.assertEqual(path.read_bytes(), before)
            self.assertEqual(configure.load_env(path)["VALUE"], "key's \\ value # preserved")

    def test_reusing_configuration_for_a_fresh_database_creates_an_admin(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            values, bootstrap = configure.collect_config(
                root, {"USER_API_MODEL_API_KEY": "chat-secret", "QWEN_DPO_API_KEY": "chat-secret", "KB_EMBEDDING_API_KEY": "embed-secret", "KB_RERANKER_API_KEY": "rerank-secret"},
                input_fn=lambda _: "", secret_fn=lambda label: "admin-password" if label.startswith("初始管理员") else "",
                ask_admin=True,
            )
            self.assertEqual(bootstrap["admin_password"], "admin-password")
            self.assertEqual(bootstrap["admin_phone"], "+8613800000000")
            self.assertEqual(values["USER_API_MODEL_API_KEY"], "chat-secret")


if __name__ == "__main__":
    unittest.main()
